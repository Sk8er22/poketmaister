import test from 'node:test';
import assert from 'node:assert/strict';
import { createLocalAI } from './adapter_core.js';

const config = { apiKey: 'public', projectId: 'project', webAppId: 'app', messagingSenderId: 'sender', webAppCheckSiteKey: 'site' };
function fixture() {
  const calls = [];
  const host = Object.assign(new EventTarget(), {
    isSecureContext: true,
    location: { hostname: 'localhost' },
    navigator: { onLine: true },
    LanguageModel: { availability: async () => 'available' },
  });
  const sdk = {
    InferenceMode: { ONLY_ON_DEVICE: 'local' }, InferenceSource: { ON_DEVICE: 'on_device' },
    initializeApp: (...args) => { calls.push(['app', ...args]); return {}; },
    initializeAppCheck: (...args) => calls.push(['check', ...args]),
    ReCaptchaEnterpriseProvider: class { constructor(key) { this.key = key; } },
    GoogleAIBackend: class {}, getAI: () => ({}),
    getGenerativeModel: (_ai, options) => {
      calls.push(['model', options]);
      return { initializeDeviceModel: () => { calls.push(['initialize']); return Promise.resolve(); },
        generateContent: async prompt => ({ response: { inferenceSource: 'on_device', text: () => JSON.stringify({ message: prompt }) } }) };
    },
  };
  return { host, sdk, calls, api: createLocalAI({ host, sdk }) };
}

test('status is passive and missing configuration is explicit', async () => {
  const { api, calls, host } = fixture();
  assert.equal(await api.status({}), 'configurationRequired');
  assert.equal(await api.status(config), 'ready');
  assert.deepEqual(calls, []);
  host.LanguageModel.availability = async () => 'downloadable';
  assert.equal(await api.status(config), 'downloadable');
  host.LanguageModel.availability = async () => 'downloading';
  assert.equal(await api.status(config), 'downloading');
  host.LanguageModel.availability = async () => 'unavailable';
  assert.equal(await api.status(config), 'unavailable');
});

test('preparation starts synchronously; generation is constrained and local', async () => {
  const { api, calls } = fixture();
  await assert.rejects(api.generate('first', 'hello', '{}'));
  const ready = api.prepare(config);
  assert.equal(calls.at(-1)[0], 'initialize');
  assert.equal(await ready, 'ready');
  assert.equal(await api.generate('first', 'hello', '{"type":"object"}'), '{"message":"hello"}');
  assert.equal(calls.at(-1)[1].mode, 'local');
  assert.deepEqual(calls.at(-1)[1].onDeviceParams.promptOptions.responseConstraint, { type: 'object' });
  assert.equal(calls.at(-1)[1].onDeviceParams.createOptions.signal.aborted, true);
  await assert.rejects(api.generate('first', 'hello', 'bad'));
});

test('a failed activation preserves the download state without enabling generation', async () => {
  const { api, sdk, host } = fixture();
  host.LanguageModel.availability = async () => 'downloading';
  sdk.getGenerativeModel = () => ({
    initializeDeviceModel: () => Promise.reject(new Error('download in progress')),
  });
  assert.equal(await api.prepare(config), 'downloading');
  await assert.rejects(api.generate('early', 'hello', '{}'), /initialize/i);
});

test('the local model works offline before App Check starts on reconnection', async () => {
  const { api, calls, host } = fixture();
  host.navigator.onLine = false;
  assert.equal(await api.prepare(config), 'ready');
  assert.equal(await api.generate('offline', 'hello', '{}'), '{"message":"hello"}');
  assert.equal(calls.filter(([type]) => type === 'check').length, 0);

  host.navigator.onLine = true;
  host.dispatchEvent(new Event('online'));
  host.dispatchEvent(new Event('online'));
  assert.equal(calls.filter(([type]) => type === 'check').length, 1);
  assert.equal(await api.generate('online', 'still local', '{}'), '{"message":"still local"}');
});

test('debug mode requires explicit localhost config and no cloud result is accepted', async () => {
  const { api, host, sdk } = fixture();
  host.location.hostname = 'example.com';
  assert.equal(await api.prepare({ ...config, appCheckDebug: true }), 'configurationRequired');
  host.location.hostname = 'localhost';
  await api.prepare({ ...config, appCheckDebug: true });
  assert.equal(host.FIREBASE_APPCHECK_DEBUG_TOKEN, true);
  sdk.getGenerativeModel = () => ({ generateContent: async () => ({ response: { inferenceSource: 'in_cloud', text: () => '{}' } }) });
  await assert.rejects(api.generate('first', 'hello', '{}'), /inference source/);
});

test('an analysis can abort its own Firebase session and the next one starts clean', async () => {
  const { api, sdk } = fixture();
  await api.prepare(config);
  const signals = [];
  sdk.getGenerativeModel = (_ai, { onDeviceParams }) => ({
    generateContent: prompt => {
      const { signal } = onDeviceParams.createOptions;
      signals.push(signal);
      if (prompt === 'old position') {
        return new Promise((_, reject) => {
          signal.addEventListener('abort', () => reject(signal.reason), { once: true });
        });
      }
      assert.equal(signal.aborted, false);
      return Promise.resolve({
        response: { inferenceSource: 'on_device', text: () => '{"reply":"current"}' },
      });
    },
  });
  const old = api.generate('old', 'old position', '{}');
  const stopped = assert.rejects(old, { name: 'AbortError' });
  api.cancel('unrelated');
  assert.equal(signals[0].aborted, false);
  api.cancel('old');
  await stopped;
  assert.equal(await api.generate('next', 'new position', '{}'), '{"reply":"current"}');
  assert.notEqual(signals[0], signals[1]);
});

test('cancel settles and releases a session whose SDK never returns', async () => {
  const { api, sdk } = fixture();
  await api.prepare(config);
  sdk.getGenerativeModel = () => ({ generateContent: () => new Promise(() => {}) });
  const stopped = assert.rejects(api.generate('stuck', 'hello', '{}'), { name: 'AbortError' });
  api.cancel('stuck');
  await Promise.race([stopped, new Promise((_, reject) => setTimeout(() => reject(new Error('still pending')), 100))]);
  const again = assert.rejects(api.generate('stuck', 'hello', '{}'), { name: 'AbortError' });
  api.cancel('stuck');
  await again;
});

test('stalled activation and status time out, and activation retries cleanly', async () => {
  const { sdk, host } = fixture();
  let attempts = 0;
  let resolveFirst;
  sdk.getGenerativeModel = () => ({ initializeDeviceModel: () => {
    attempts++;
    return attempts === 1 ? new Promise(resolve => { resolveFirst = resolve; }) : Promise.resolve();
  } });
  const api = createLocalAI({ sdk, host, activationTimeoutMs: 20 });
  assert.equal(await api.prepare(config), 'unavailable');
  assert.equal(await api.prepare(config), 'ready');
  resolveFirst();
  await Promise.resolve();
  assert.equal(attempts, 2);
  host.LanguageModel.availability = () => new Promise(() => {});
  assert.equal(await api.status(config), 'unavailable');
});
