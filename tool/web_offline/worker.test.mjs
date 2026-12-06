import assert from 'node:assert/strict';
import { createHash, webcrypto } from 'node:crypto';
import { mkdtemp, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import vm from 'node:vm';
import { prepareOfflineBuild } from './prepare.mjs';

const scope = 'https://practice.example/poketmaister/';
const hash = (bytes) => createHash('sha256').update(bytes).digest('hex');
const source = await readFile(new URL('./worker.js', import.meta.url), 'utf8');

function worker(id, bodies, served = bodies, workerScope = scope) {
  const scope = workerScope;
  let skipped = 0;
  const listeners = new Map();
  const stored = new Map();
  const sent = [];
  let offline = false;
  const release = {
    id,
    files: Object.entries(bodies).map(([path, body]) => [path, hash(body)]),
  };
  const caches = {
    async open(name) {
      if (!stored.has(name)) stored.set(name, new Map());
      const contents = stored.get(name);
      return {
        async put(url, response) { contents.set(url, response.clone()); },
        async match(url) { return contents.get(url)?.clone(); },
      };
    },
    async keys() { return [...stored.keys()]; },
    async delete(name) { return stored.delete(name); },
  };
  vm.runInNewContext(source.replace('/* POKETMAISTER_RELEASE */ null', JSON.stringify(release)), {
    self: { registration: { scope }, skipWaiting: async () => { skipped++; }, addEventListener: (type, listener) => listeners.set(type, listener) },
    caches,
    URL,
    Response,
    crypto: webcrypto,
    async fetch(url, options) {
      sent.push({ url, options });
      if (offline) throw new Error('No connection');
      const body = served[url.slice(scope.length)];
      return body === undefined ? new Response(null, { status: 404 }) : new Response(body);
    },
  });
  return {
    stored,
    sent,
    get skipped() { return skipped; },
    goOffline() { offline = true; },
    lifecycle(type) {
      let work;
      listeners.get(type)({ waitUntil: (promise) => { work = promise; } });
      return work;
    },
    request(url, { method = 'GET', mode = 'cors', headers = {} } = {}) {
      let response;
      listeners.get('fetch')({
        request: { url: new URL(url, scope).href, method, mode, headers: new Headers(headers) },
        respondWith: (value) => { response = value; },
      });
      return response;
    },
  };
}

test('serves the installed app offline without intercepting unrelated requests', async () => {
  const app = worker('current', { 'index.html': 'Pocketmaister', 'main.dart.js': 'game' });
  await app.lifecycle('install');
  await app.lifecycle('activate');
  app.goOffline();
  assert.equal(await (await app.request('?review=1', { mode: 'navigate' })).text(), 'Pocketmaister');
  assert.equal(await (await app.request('main.dart.js')).text(), 'game');
  assert.equal(app.sent.length, 2);
  assert.equal(app.sent[0].options.credentials, 'omit');
  assert.equal(app.request('https://firebase.example/model'), undefined);
  assert.equal(app.request('/other-app/', { mode: 'navigate' }), undefined);
  assert.equal(app.request('settings', { mode: 'navigate' }), undefined);
  assert.equal(app.request('index.html', { method: 'POST' }), undefined);
});

test('a partial deployment cannot replace an existing release', async () => {
  const app = worker('next',
    { 'index.html': 'next', 'main.dart.js': 'new hash' },
    { 'index.html': 'next', 'main.dart.js': 'old bytes' });
  const previous = 'poketmaister-offline:/poketmaister/:previous';
  app.stored.set(previous, new Map());
  await assert.rejects(app.lifecycle('install'), /asset changed during download/);
  assert.deepEqual([...app.stored.keys()], [previous]);
});

test('loopback updates activate only after a fully validated install', async () => {
  for (const host of ['localhost', '127.0.0.1', '[::1]']) {
    const localScope = `http://${host}:8080/poketmaister/`;
    const good = worker('next', { 'index.html': 'next' }, undefined, localScope);
    const previous = 'poketmaister-offline:/poketmaister/:previous';
    good.stored.set(previous, new Map());
    await good.lifecycle('install');
    assert.equal(good.skipped, 1, host);
    await good.lifecycle('activate');
    assert.ok(good.stored.has(previous), host);
    const partial = worker('next', { 'index.html': 'next' }, { 'index.html': 'old' }, localScope);
    await assert.rejects(partial.lifecycle('install'));
    assert.equal(partial.skipped, 0, host);
  }
});

test('public and localhost-like hosts keep the normal waiting lifecycle', async () => {
  for (const host of ['practice.example', 'localhost.example', '127.0.0.1.example']) {
    const app = worker('next', { 'index.html': 'next' }, undefined, `https://${host}/poketmaister/`);
    await app.lifecycle('install');
    assert.equal(app.skipped, 0, host);
  }
});

test('loopback retains only the current and most recent previous scoped release', async () => {
  const app = worker('third', { 'index.html': 'third' }, undefined, 'http://localhost:8080/poketmaister/');
  const first = 'poketmaister-offline:/poketmaister/:first';
  const second = 'poketmaister-offline:/poketmaister/:second';
  const third = 'poketmaister-offline:/poketmaister/:third';
  const other = 'poketmaister-offline:/other/:first';
  app.stored.set(first, new Map());
  app.stored.set(other, new Map());
  app.stored.set(second, new Map());
  await app.lifecycle('install');
  await app.lifecycle('activate');
  assert.deepEqual([...app.stored.keys()], [other, second, third]);
});

test('activation removes old caches belonging to the current scope only', async () => {
  const app = worker('current', { 'index.html': 'Pocketmaister' });
  const old = 'poketmaister-offline:/poketmaister/:old';
  const other = 'poketmaister-offline:/other/:old';
  app.stored.set(old, new Map());
  app.stored.set(other, new Map());
  app.stored.set('unrelated', new Map());
  await app.lifecycle('install');
  await app.lifecycle('activate');
  assert.deepEqual([...app.stored.keys()], [other, 'unrelated', 'poketmaister-offline:/poketmaister/:current']);
});

test('packaging is deterministic and changes the release when an asset changes', async (t) => {
  const directory = await mkdtemp(join(tmpdir(), 'poketmaister-offline-'));
  t.after(() => rm(directory, { recursive: true, force: true }));
  for (const folder of ['assets', 'canvaskit', 'icons']) await mkdir(join(directory, folder));
  const files = [
    'index.html', 'main.dart.js', 'poketmaister_local_ai.js', 'manifest.json', 'favicon.png',
    'favicon-dark.png', 'canvaskit/canvaskit.js', 'canvaskit/canvaskit.wasm',
    'assets/chess.txt', 'icons/icon.png', 'unrelated.map',
  ];
  for (const name of files) await writeFile(join(directory, name), name);
  await writeFile(join(directory, 'flutter_bootstrap.js'), 'const enabled = /* POKETMAISTER_OFFLINE */ false;');
  const first = await prepareOfflineBuild(directory);
  const second = await prepareOfflineBuild(directory);
  assert.equal(first.id, second.id);
  assert.match(await readFile(join(directory, 'flutter_bootstrap.js'), 'utf8'), /OFFLINE \*\/ true/);
  assert.ok(!first.files.some(([path]) => path === 'unrelated.map'));
  await writeFile(join(directory, 'assets/chess.txt'), 'updated');
  const updated = await prepareOfflineBuild(directory);
  assert.notEqual(first.id, updated.id);
});
