import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const revision = 'd5d49f12ea70fea14f5ee406bedd24d6c22801ca';

export function verifySdk(output) {
  const pin = JSON.parse(readFileSync(new URL('../.fvmrc', import.meta.url), 'utf8'));
  if (pin.flutter !== 'custom_internal-flutter') throw new Error('Unexpected FVM pin');
  // FVM may print local alias warnings before the machine-readable output.
  const sdk = JSON.parse(output.slice(output.indexOf('{')));
  if (sdk.frameworkRevision !== revision || sdk.dartSdkVersion !== '3.14.4') {
    throw new Error(`Expected Flutter ${revision} with Dart 3.14.4`);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  verifySdk(readFileSync(0, 'utf8'));
}
