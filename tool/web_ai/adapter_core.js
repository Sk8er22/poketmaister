// The injected SDK boundary keeps behaviour testable without a browser or network.
export function createLocalAI({ sdk, host, activationTimeoutMs = 85000 }) {
  let model = null;
  let ai = null;
  let configFingerprint = null;
  let prepared = false;
  let preparing = null;
  const generations = new Map();
  const createOptions = { expectedInputs: [{ type: 'text', languages: ['en', 'es'] }],
    expectedOutputs: [{ type: 'text', languages: ['en', 'es'] }] };

  function valid(config) {
    return config && ['apiKey', 'projectId', 'webAppId', 'messagingSenderId', 'webAppCheckSiteKey']
      .every(key => typeof config[key] === 'string' && config[key].trim().length > 0)
      && (!config.appCheckDebug || ['localhost', '127.0.0.1', '[::1]'].includes(host.location.hostname));
  }
  function initialize(config) {
    const fingerprint = JSON.stringify([config.apiKey, config.projectId, config.webAppId,
      config.messagingSenderId, config.webAppCheckSiteKey, !!config.appCheckDebug, config.authDomain || '']);
    if (model) {
      if (fingerprint !== configFingerprint) throw new Error('Reload before changing Firebase configuration');
      return;
    }
    const app = sdk.initializeApp({ apiKey: config.apiKey, projectId: config.projectId,
      appId: config.webAppId, messagingSenderId: config.messagingSenderId,
      ...(config.authDomain ? { authDomain: config.authDomain } : {}) }, 'poketmaister-local-ai');
    const startAppCheck = () => {
      if (config.appCheckDebug) host.FIREBASE_APPCHECK_DEBUG_TOKEN = true;
      sdk.initializeAppCheck(app, {
        provider: new sdk.ReCaptchaEnterpriseProvider(config.webAppCheckSiteKey),
        isTokenAutoRefreshEnabled: true,
      });
    };
    if (host.navigator?.onLine === false) {
      host.addEventListener('online', startAppCheck, { once: true });
    } else {
      startAppCheck();
    }
    ai = sdk.getAI(app, { backend: new sdk.GoogleAIBackend() });
    model = sdk.getGenerativeModel(ai, { mode: sdk.InferenceMode.ONLY_ON_DEVICE,
      onDeviceParams: { createOptions } });
    configFingerprint = fingerprint;
  }
  class ActivationTimeout extends Error {}
  async function bounded(operation) {
    let timer;
    try {
      return await Promise.race([
        operation,
        new Promise((_, reject) => { timer = setTimeout(() => reject(new ActivationTimeout('Model activation timed out')), activationTimeoutMs); }),
      ]);
    } finally {
      clearTimeout(timer);
    }
  }
  async function availability() {
    if (!host.isSecureContext || !host.LanguageModel || typeof host.LanguageModel.availability !== 'function') return 'unavailable';
    const state = await bounded(host.LanguageModel.availability(createOptions));
    if (state === 'available') return 'ready';
    if (state === 'downloadable' || state === 'downloading') return state;
    return 'unavailable';
  }
  return {
    async status(config) {
      if (!valid(config)) return 'configurationRequired';
      try { return await availability(); } catch (_) { return 'unavailable'; }
    },
    // Do not add an await before initializeDeviceModel: this is called from a user gesture.
    prepare(config) {
      if (!valid(config)) return Promise.resolve('configurationRequired');
      if (!host.isSecureContext || !host.LanguageModel) return Promise.resolve('unavailable');
      try {
        initialize(config);
        if (!preparing) {
          preparing = bounded(model.initializeDeviceModel()).then(() => { prepared = true; return 'ready'; })
            .catch(async error => {
              prepared = false;
              if (error instanceof ActivationTimeout) return 'unavailable';
              const state = await availability().catch(() => 'unavailable');
              return state === 'ready' ? 'unavailable' : state;
            })
            .finally(() => { preparing = null; });
        }
        return preparing;
      } catch (_) { return Promise.resolve('unavailable'); }
    },
    async generate(requestId, prompt, schemaJson) {
      if (!prepared || !ai) throw new Error('Initialize the on-device model first');
      if (typeof requestId !== 'string' || !requestId || generations.has(requestId)) {
        throw new Error('A unique request ID is required');
      }
      if (typeof prompt !== 'string' || !prompt.trim()) throw new Error('Prompt is required');
      const schema = typeof schemaJson === 'string' ? JSON.parse(schemaJson) : schemaJson;
      if (!schema || typeof schema !== 'object' || Array.isArray(schema)) throw new Error('JSON schema is required');
      const generation = new AbortController();
      generations.set(requestId, generation);
      try {
        const constrained = sdk.getGenerativeModel(ai, {
          mode: sdk.InferenceMode.ONLY_ON_DEVICE,
          onDeviceParams: {
            createOptions: { ...createOptions, signal: generation.signal },
            promptOptions: { responseConstraint: schema },
          },
        });
        const aborted = new Promise((_, reject) => {
          generation.signal.addEventListener('abort', () => reject(generation.signal.reason), { once: true });
        });
        const result = await Promise.race([constrained.generateContent(prompt), aborted]);
        generation.signal.throwIfAborted();
        if (result.response.inferenceSource !== sdk.InferenceSource.ON_DEVICE) throw new Error('Unexpected inference source');
        const text = result.response.text();
        JSON.parse(text);
        return text;
      } finally {
        generations.delete(requestId);
        generation.abort();
      }
    },
    cancel(requestId) {
      generations.get(requestId)?.abort();
    },
  };
}
