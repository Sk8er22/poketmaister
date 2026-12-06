import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

test('canonical domain redirects precede the preview-safe SPA fallback', async () => {
  const rules = await readFile(new URL('../../web/_redirects', import.meta.url), 'utf8');
  assert.equal(rules, [
    'https://poketmaister.com/* https://pocketmaister.com/:splat 301!',
    'https://www.poketmaister.com/* https://pocketmaister.com/:splat 301!',
    'https://www.pocketmaister.com/* https://pocketmaister.com/:splat 301!',
    '/* /index.html 200',
    '',
  ].join('\n'));
});
