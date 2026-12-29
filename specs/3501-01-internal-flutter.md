# CODE-FLUTTER-3501-01 · Pocketmaister

Acceptance criteria

1. FVM selects `custom_internal-flutter` at framework revision
   `d5d49f12ea70fea14f5ee406bedd24d6c22801ca` with Dart 3.14.4.
   Resolve the committed lock, generate localizations and run static analysis.
2. Build the debug asset bundle and the offline web app from
   `lib/main_prod.dart`. Reuse dependency caches and avoid repeated resolution
   in CI. Keep outputs, credentials and signing material out of shared caches.
3. Enable Gradle task caching and Apple compilation caching where supported.
   Apply optimized R8 and resource shrinking to both release flavors even
   without signing material. Preserve signing selection and plugin integration.
4. Audit direct and deferred links from the production entry through native
   declarations. Preserve the OAuth callback and web redirects. Avoid enabling
   sample routes or adding unregistered domains.
5. Test a live narrow-wide-narrow resize in the studio, including navigation
   between board and chat, without overflow or loss of the selected exercise.
   Run the Flutter unit and widget suite and the web and tooling checks.
