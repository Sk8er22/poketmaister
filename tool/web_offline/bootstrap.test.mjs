import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import vm from 'node:vm';

const source = await readFile(new URL('../../web/flutter_bootstrap.js', import.meta.url), 'utf8');
const baseURI = 'https://practice.example/poketmaister/';

test('the professor tab icon follows explicit and system appearance', () => {
  const icon = { href: new URL('favicon.png', baseURI).href };
  const system = Object.assign(new EventTarget(), { matches: true });
  const window = {
    matchMedia(query) {
      assert.equal(query, '(prefers-color-scheme: dark)');
      return system;
    },
  };
  vm.runInNewContext(
    source.replace('{{flutter_js}}', '').replace('{{flutter_build_config}}', ''),
    {
      URL,
      window,
      navigator: {},
      document: {
        baseURI,
        getElementById(id) {
          assert.equal(id, 'poketmaister-tab-icon');
          return icon;
        },
      },
      _flutter: { loader: { load() {} } },
    },
  );
  assert.equal(icon.href, `${baseURI}favicon-dark.png`);
  window.poketmaisterSetAppearance('light');
  assert.equal(icon.href, `${baseURI}favicon.png`);
  system.dispatchEvent(new Event('change'));
  assert.equal(icon.href, `${baseURI}favicon.png`);
  window.poketmaisterSetAppearance('system');
  assert.equal(icon.href, `${baseURI}favicon-dark.png`);
  system.matches = false;
  system.dispatchEvent(new Event('change'));
  assert.equal(icon.href, `${baseURI}favicon.png`);
  window.poketmaisterSetAppearance('dark');
  assert.equal(icon.href, `${baseURI}favicon-dark.png`);
});

test('web entrypoint loads the local adapter and Flutter bootstrap', async () => {
  const html = await readFile(new URL('../../web/index.html', import.meta.url), 'utf8');
  assert.match(html, /src="poketmaister_local_ai\.js"/);
  assert.match(html, /src="flutter_bootstrap\.js"/);
});
