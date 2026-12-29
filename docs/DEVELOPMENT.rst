Run Pocketmaister locally
=========================

Use FVM with the preinstalled ``custom_internal-flutter`` SDK, Node.js,
platform tooling and CocoaPods for Apple platforms. The SDK check expects
revision ``d5d49f12ea70fea14f5ee406bedd24d6c22801ca`` and Dart 3.14.4.
Use your own Firebase project. This repository intentionally does
not contain project configuration, credentials or signing identities.

.. code-block:: sh

    fvm flutter --version --machine | node tool/verify_sdk.mjs
    fvm flutter pub get --enforce-lockfile
    fvm flutter gen-l10n

Generated Dart sources needed by the current tree are included. To regenerate
serialization, routing and database sources after changes:

.. code-block:: sh

    fvm dart run build_runner build --delete-conflicting-outputs

Create a private Dart defines JSON file outside this checkout. Use your own
values for FIREBASE_PROJECT_ID, FIREBASE_MESSAGING_SENDER_ID,
FIREBASE_AUTH_DOMAIN, FIREBASE_API_KEY and FIREBASE_WEB_APP_ID. For mobile,
provide FIREBASE_ANDROID_API_KEY and FIREBASE_ANDROID_APP_ID, or
FIREBASE_IOS_API_KEY and FIREBASE_IOS_APP_ID. Configure
FIREBASE_GOOGLE_WEB_CLIENT_ID and FIREBASE_GOOGLE_IOS_CLIENT_ID for the
corresponding native OAuth flows. FIREBASE_WEB_APP_CHECK_SITE_KEY is needed
for the web on-device bridge. To expose Apple sign-in on web, configure an
Apple Services ID and the Firebase Apple provider, then set
FIREBASE_WEB_APPLE_SIGN_IN=true in your private defines. Never commit the file.

Enable the sign-in providers you need in Firebase Authentication, register
web origins and mobile app IDs, and configure your own OAuth client IDs and
platform signing fingerprints. The source uses org.example.poketmaister and
org.example.poketmaister.qa as example IDs: replace them consistently in the
Android application ID, Kotlin package, platform channels, iOS/macOS bundle
IDs and Firebase registrations before publishing. Set an Apple development
team and the GOOGLE_REVERSED_CLIENT_ID Xcode build setting to your own values.

Configure Firebase App Check for each registered app: reCAPTCHA Enterprise
on web, Play Integrity on Android, and App Attest/DeviceCheck on Apple
platforms, as supported by the device. Debug providers are for local debugging
only; register debug tokens in your own project and never commit them. Verify
model eligibility and availability on actual devices. Android uses the Firebase
on-device preview; Apple uses the system language model on supported OS and
hardware; browser availability requires a supported browser and device. The
model may require a separate download. Practice is still available when it is
unavailable.

Run Chrome or a QA device with your own private file.

.. code-block:: sh

    fvm flutter run -t lib/main.dart -d chrome --dart-define-from-file=/path/to/private-defines.json
    fvm flutter run -t lib/main.dart --flavor qa -d <device-id> --dart-define-from-file=/path/to/private-defines.json

For iOS use scheme QA and configure its signing and OAuth build settings. The
Android and iOS release signing configuration belongs on your own machine or
CI and is not included here.

Production builds and CI
------------------------

Use ``lib/main_prod.dart`` for the production entry. It delegates to the same
studio startup as ``lib/main.dart``. Android names the flavor ``production``
and iOS names the scheme ``Production``. The debug bundle below checks Dart
and assets only. It does not run Gradle, select a flavor or sign an app.

.. code-block:: sh

    fvm flutter build bundle --debug --no-pub -t lib/main_prod.dart

Resolve packages once per checkout before running checks and builds with
``--no-pub``. Reuse Pub and npm download caches on trusted runners. Key them
by OS, architecture, toolchain revision and the corresponding lockfile.
Run ``npm ci`` once in ``tool/web_ai`` for both the adapter tests and build.
Keep generated outputs, ``.dart_tool``, ``node_modules``, DerivedData and
signing files out of shared caches.

Gradle reuses cacheable task outputs locally. Keep the Gradle wrapper and
dependency caches scoped to the runner and compatible JDK and Gradle versions.
Both Android release flavors use optimized R8 defaults and resource shrinking
even without local signing material. Check release behavior on a configured
native host before distribution. Xcode compilation caching is enabled for
iOS Production and macOS where supported. Reuse the per-user SwiftPM
repository cache and keep checkouts local to each workspace.

Launch and links
----------------

Production registers the coach and opens the studio through the access screen.
The template router, its pending-link manager and the Branch session are
outside this startup path. Android declares a launcher, and the Apple URL
scheme handles Google sign-in. Web redirects retain paths on the canonical
host. They provide no native app association or deferred install attribution.
Enabling either requires registered domains, a provider configuration and
a defined destination after sign-in.

Offline web build
-----------------

The checked-in web adapter is produced from tool/web_ai and pinned by its npm
lockfile. To reproduce it and create the offline-ready web output:

.. code-block:: sh

    cd tool/web_ai
    npm ci
    npm run build
    cd ../..
    ./tool/build_web.sh --dart-define-from-file=/path/to/private-defines.json

The script builds without Flutter's web resources CDN, then prepares a
content-hashed offline worker. Serve build/web over HTTPS or localhost; a user
must load the app online once to populate its cache. Firebase sign-in and any
initial model download still require connectivity. A plain flutter build web
alone does not perform the offline preparation step.

Checks
------

Use the same adapter installation as the offline build. For a checks-only
checkout, run ``npm ci`` in ``tool/web_ai`` first.

.. code-block:: sh

    fvm flutter test --no-pub
    fvm flutter analyze --no-pub
    node --test tool/production.test.mjs tool/web_offline/*.test.mjs
    cd tool/web_ai && npm test

A successful test suite does not establish device model availability, store
signing, OAuth provider setup, or production readiness. Validate those on your
own registered applications and target devices.

The checked-in web/drift_worker.js and web/sqlite3.wasm match the drift
2.35.4 release; see NOTICE for provenance. When updating drift, replace both
with artifacts from the same compatible release, and serve WebAssembly with
Content-Type: application/wasm.
