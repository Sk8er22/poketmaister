import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { verifySdk } from './verify_sdk.mjs';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');

test('both release flavors shrink code and resources independently of signing', () => {
  const types = read('android/app/build.gradle').split('buildTypes {')[1];
  const release = types.match(/debug\s*\{[^}]*\}\s*release\s*\{([^{}]*)/);
  assert.ok(release, 'release must be configured outside the signing condition');
  assert.match(release[1], /minifyEnabled true/);
  assert.match(release[1], /shrinkResources true/);
  assert.match(release[1], /proguardFiles getDefaultProguardFile\('proguard-android-optimize\.txt'\)\s*$/m);
  assert.match(read('android/gradle.properties'), /^org\.gradle\.caching=true$/m);
  assert.doesNotMatch(release[1], /-dont(?:shrink|optimize|obfuscate)/);
});

test('production uses the studio, with OAuth separate from sample links', () => {
  assert.match(read('lib/main_prod.dart'), /poketmaister\/main\.dart/);
  assert.match(read('lib/main.dart'), /Dependencies\.registerCoach\(/);
  const coach = read('lib/util/dependencies.dart').split('static void registerCoach(')[1];
  assert.doesNotMatch(coach.split('\n  }')[0], /BranchApi|initBranchSession|DeepLinkManager/);
  const manifest = read('android/app/src/main/AndroidManifest.xml');
  assert.match(manifest, /android.intent.action.MAIN/);
  assert.doesNotMatch(manifest, /screenOrientation|resizeableActivity="false"|android.intent.action.VIEW/);
  for (const platform of ['ios', 'macos']) {
    const info = read(platform + '/Runner/Info.plist');
    assert.match(info, /\$\(GOOGLE_REVERSED_CLIENT_ID\)/);
    assert.doesNotMatch(info, /branch_universal_link_domains/);
  }
  for (const scheme of ['Production', 'QA']) {
    assert.doesNotMatch(read('ios/Runner/' + scheme + '.entitlements'), /associated-domains/);
  }
});

test('SDK guard tolerates FVM warnings but rejects mismatches', () => {
  const sdk = {
    frameworkRevision: 'd5d49f12ea70fea14f5ee406bedd24d6c22801ca',
    dartSdkVersion: '3.14.4',
  };
  verifySdk('[WARN] local alias\n' + JSON.stringify(sdk));
  for (const change of [{ frameworkRevision: 'other' }, { dartSdkVersion: '3.14.0' }]) {
    assert.throws(() => verifySdk(JSON.stringify({ ...sdk, ...change })), /Expected Flutter/);
  }
  assert.throws(() => verifySdk('unavailable'));
});

test('web uses the verified production SDK and reuses resolved dependencies', () => {
  const script = read('tool/build_web.sh');
  assert.match(script, /flutter --version --machine \| node tool\/verify_sdk.mjs\s+"\$fvm_cli" flutter build web --no-pub --no-web-resources-cdn/);
  assert.match(script, /--target=lib\/main_prod\.dart/);
  assert.match(script, /node tool\/web_offline\/prepare\.mjs/);
});
