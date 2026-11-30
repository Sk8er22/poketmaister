import { createHash } from 'node:crypto';
import { readFile, readdir, rename, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const bootstrapMarker = /\/\* POKETMAISTER_OFFLINE \*\/ (?:false|true)/;
const releaseMarker = '/* POKETMAISTER_RELEASE */ null';
const required = [
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
  'poketmaister_local_ai.js',
  'manifest.json',
  'favicon.png',
  'favicon-dark.png',
  'canvaskit/canvaskit.js',
  'canvaskit/canvaskit.wasm',
];

const digest = (value) => createHash('sha256').update(value).digest('hex');

async function assetPaths(root, dir) {
  const entries = await readdir(resolve(root, dir), { withFileTypes: true });
  return (await Promise.all(entries.map((entry) => {
    const path = `${dir}/${entry.name}`;
    if (entry.isDirectory()) return assetPaths(root, path);
    return entry.isFile() ? [path] : [];
  }))).flat();
}

export async function prepareOfflineBuild(root) {
  const assets = await assetPaths(root, 'assets');
  const icons = await assetPaths(root, 'icons');
  if (assets.length === 0 || icons.length === 0) {
    throw new Error('The Flutter build must contain both assets and icons.');
  }

  const bootstrapPath = resolve(root, 'flutter_bootstrap.js');
  const sourceBootstrap = await readFile(bootstrapPath, 'utf8');
  if (!bootstrapMarker.test(sourceBootstrap)) throw new Error('Pocketmaister bootstrap not found.');
  const bootstrap = sourceBootstrap.replace(bootstrapMarker, '/* POKETMAISTER_OFFLINE */ true');
  const paths = [...required, ...assets, ...icons].sort();
  const files = await Promise.all(paths.map(async (path) => [
    path,
    digest(path === 'flutter_bootstrap.js' ? bootstrap : await readFile(resolve(root, path))),
  ]));
  const worker = await readFile(new URL('./worker.js', import.meta.url), 'utf8');
  const id = digest(JSON.stringify({ files, worker: digest(worker) }));
  const workerPath = resolve(root, 'poketmaister-worker.js');
  await writeFile(`${workerPath}.tmp`, worker.replace(releaseMarker, JSON.stringify({ id, files })));
  await rename(`${workerPath}.tmp`, workerPath);
  await writeFile(`${bootstrapPath}.tmp`, bootstrap);
  await rename(`${bootstrapPath}.tmp`, bootstrapPath);
  return { id, files };
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const release = await prepareOfflineBuild(resolve(process.argv[2] ?? 'build/web'));
  console.log(`Prepared ${release.files.length} offline assets for Pocketmaister.`);
}
