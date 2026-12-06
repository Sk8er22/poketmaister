Run Pocketmaister locally
=========================

Install FVM, Flutter 3.50.0, Node.js, platform tooling and CocoaPods for Apple
platforms. Use your own Firebase project. This repository intentionally does
not contain project configuration, credentials or signing identities.

.. code-block:: sh

    fvm flutter --version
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

.. code-block:: sh

    fvm flutter test
    fvm flutter analyze
    node --test tool/web_offline/*.test.mjs
    cd tool/web_ai && npm ci && npm test

A successful test suite does not establish device model availability, store
signing, OAuth provider setup, or production readiness. Validate those on your
own registered applications and target devices.

The checked-in web/drift_worker.js and web/sqlite3.wasm match the drift
2.35.4 release; see NOTICE for provenance. When updating drift, replace both
with artifacts from the same compatible release, and serve WebAssembly with
Content-Type: application/wasm.
