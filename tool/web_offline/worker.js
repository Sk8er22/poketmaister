'use strict';

// Replaced with the paths and digests of the compiled release by prepare.mjs.
const release = /* POKETMAISTER_RELEASE */ null;
const scope = new URL(self.registration.scope);
const loopbackPreview = ['localhost', '127.0.0.1', '[::1]'].includes(scope.hostname);
const cachePrefix = `poketmaister-offline:${scope.pathname}:`;
const cacheName = `${cachePrefix}${release.id}`;
const indexUrl = new URL('index.html', scope);
const assets = new Map(
  release.files.map(([path, digest]) => [new URL(path, scope).href, digest]),
);

async function fetchReleaseAsset(url, expected) {
  const response = await fetch(url, {
    cache: 'reload',
    credentials: 'omit',
    redirect: 'error',
  });
  if (!response.ok) throw new Error(`Could not load app asset ${url}`);

  const bytes = await response.clone().arrayBuffer();
  const digest = Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', bytes)))
    .map((byte) => byte.toString(16).padStart(2, '0')).join('');
  if (digest !== expected) throw new Error(`App asset changed during download: ${url}`);
  return response;
}

async function installRelease() {
  const cache = await caches.open(cacheName);
  const results = await Promise.allSettled(Array.from(assets, async ([url, digest]) => {
    await cache.put(url, await fetchReleaseAsset(url, digest));
  }));
  const failure = results.find((result) => result.status === 'rejected');
  if (failure) {
    await caches.delete(cacheName);
    throw failure.reason;
  }
}

async function removePreviousReleases() {
  const names = await caches.keys();
  const previous = names.filter((name) => name.startsWith(cachePrefix) && name !== cacheName);
  if (loopbackPreview) previous.pop();
  await Promise.all(previous.map((name) => caches.delete(name)));
}

async function serveReleaseAsset(url, digest) {
  try {
    const cache = await caches.open(cacheName);
    const cached = await cache.match(url);
    if (cached) return cached;

    const response = await fetchReleaseAsset(url, digest);
    await cache.put(url, response.clone());
    return response;
  } catch (_) {
    return Response.error();
  }
}

// Public releases wait for existing tabs; loopback previews activate on reload.
self.addEventListener('install', (event) => event.waitUntil((async () => {
  await installRelease();
  if (loopbackPreview) await self.skipWaiting();
})()));
self.addEventListener('activate', (event) => event.waitUntil(removePreviousReleases()));
self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('Range')) return;

  const url = new URL(request.url);
  if (url.origin !== scope.origin) return;
  const appEntry = url.pathname === scope.pathname || url.pathname === indexUrl.pathname;
  const assetUrl = request.mode === 'navigate' && appEntry ? indexUrl.href : url.href;
  const digest = assets.get(assetUrl);
  if (digest) event.respondWith(serveReleaseAsset(assetUrl, digest));
});
