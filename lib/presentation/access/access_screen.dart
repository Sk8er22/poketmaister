import 'package:poketmaister/data/access/local_access_repository.dart';
import 'package:poketmaister/presentation/access/access_controller.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Translated text is supplied by the app's localization boundary.
class AccessStrings {
  const AccessStrings({
    required this.welcomeTitle,
    required this.welcomeBody,
    required this.signIn,
    required this.createAccount,
    required this.username,
    required this.password,
    required this.passwordHint,
    required this.localNotice,
    required this.invalidCredentials,
    required this.usernameTaken,
    required this.invalidInput,
    required this.storageError,
    required this.tutorialOneTitle,
    required this.tutorialOneBody,
    required this.tutorialTwoTitle,
    required this.tutorialTwoBody,
    required this.tutorialThreeTitle,
    required this.tutorialThreeBody,
    required this.next,
    required this.letsPlay,
    required this.signOut,
    required this.firebaseEmail,
    required this.firebaseNotice,
    required this.firebaseInvalidCredentials,
    required this.firebaseEmailTaken,
    required this.firebaseInvalidInput,
    required this.firebaseAccessError,
    required this.firebasePasswordReset,
    required this.firebaseResetSent,
    required this.firebaseGoogle,
    required this.firebaseApple,
    required this.importDeviceProfile,
    required this.importProfileInstructions,
    required this.importProfileAction,
    required this.importProfileDone,
  });
  final String welcomeTitle,
      welcomeBody,
      signIn,
      createAccount,
      username,
      password,
      passwordHint,
      localNotice,
      invalidCredentials,
      usernameTaken,
      invalidInput,
      storageError,
      tutorialOneTitle,
      tutorialOneBody,
      tutorialTwoTitle,
      tutorialTwoBody,
      tutorialThreeTitle,
      tutorialThreeBody,
      next,
      letsPlay,
      signOut,
      firebaseEmail,
      firebaseNotice,
      firebaseInvalidCredentials,
      firebaseEmailTaken,
      firebaseInvalidInput,
      firebaseAccessError,
      firebasePasswordReset,
      firebaseResetSent,
      firebaseGoogle,
      firebaseApple,
      importDeviceProfile,
      importProfileInstructions,
      importProfileAction,
      importProfileDone;
}

class AccessScreen extends StatefulWidget {
  const AccessScreen({
    required this.controller,
    required this.strings,
    super.key,
  });
  final AccessController controller;
  final AccessStrings strings;
  @override
  State<AccessScreen> createState() => _AccessScreenState();
}

class _AccessScreenState extends State<AccessScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _legacyUsername = TextEditingController();
  final _legacyPassword = TextEditingController();
  bool _showImport = false;
  bool _creating = false;
  int _step = 0;
  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _legacyUsername.dispose();
    _legacyPassword.dispose();
    super.dispose();
  }

  String _error(AccessFailure error, bool firebase) {
    final s = widget.strings;
    return switch (error) {
      AccessFailure.invalidInput =>
        firebase ? s.firebaseInvalidInput : s.invalidInput,
      AccessFailure.usernameTaken =>
        firebase ? s.firebaseEmailTaken : s.usernameTaken,
      AccessFailure.invalidCredentials =>
        firebase ? s.firebaseInvalidCredentials : s.invalidCredentials,
      AccessFailure.storageError =>
        firebase ? s.firebaseAccessError : s.storageError,
    };
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final controller = widget.controller;
      final s = widget.strings;
      final colors = Theme.of(context).colorScheme;
      final capabilities = controller.capabilities;
      final firebase = capabilities.emailPassword;
      final showApple =
          capabilities.apple &&
          (kIsWeb ||
              defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS);
      if (controller.status == AccessStatus.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      final onboarding = controller.status == AccessStatus.onboarding;
      final titles = [
        s.tutorialOneTitle,
        s.tutorialTwoTitle,
        s.tutorialThreeTitle,
      ];
      final bodies = [
        s.tutorialOneBody,
        s.tutorialTwoBody,
        s.tutorialThreeBody,
      ];
      return SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ProfessorMark(asset: ProfessorMark.mainAsset, size: 94),
                  const SizedBox(height: 24),
                  ChessGlass(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (onboarding) ...[
                          Row(
                            children: List.generate(
                              3,
                              (i) => Expanded(
                                child: Container(
                                  height: 4,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: i <= _step
                                        ? colors.primary
                                        : colors.primary.withValues(alpha: .2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            titles[_step],
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            bodies[_step],
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 28),
                          FilledButton(
                            onPressed: controller.busy
                                ? null
                                : () {
                                    if (_step < 2) {
                                      setState(() => _step++);
                                    } else {
                                      controller.completeOnboarding();
                                    }
                                  },
                            child: Text(_step < 2 ? s.next : s.letsPlay),
                          ),
                          if (controller.importLegacy != null)
                            _legacyImport(controller, s, colors),
                          TextButton(
                            onPressed: controller.busy
                                ? null
                                : () {
                                    _step = 0;
                                    _showImport = false;
                                    _legacyUsername.clear();
                                    _legacyPassword.clear();
                                    controller.signOut();
                                  },
                            child: Text(s.signOut),
                          ),
                        ] else ...[
                          Text(
                            s.welcomeTitle,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s.welcomeBody,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),
                          AutofillGroup(
                            onDisposeAction: AutofillContextAction.cancel,
                            child: Column(
                              children: [
                                TextField(
                                  controller: _username,
                                  enabled: !controller.busy,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: [
                                    if (firebase)
                                      AutofillHints.email
                                    else
                                      AutofillHints.username,
                                  ],
                                  keyboardType: firebase
                                      ? TextInputType.emailAddress
                                      : TextInputType.text,
                                  maxLength: firebase ? 254 : 32,
                                  autocorrect: false,
                                  decoration: InputDecoration(
                                    labelText: firebase
                                        ? s.firebaseEmail
                                        : s.username,
                                    counterText: '',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _password,
                                  enabled: !controller.busy,
                                  obscureText: true,
                                  autofillHints: [
                                    _creating
                                        ? AutofillHints.newPassword
                                        : AutofillHints.password,
                                  ],
                                  maxLength: 128,
                                  autocorrect: false,
                                  onSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: s.password,
                                    counterText: '',
                                    helperText: _creating
                                        ? s.passwordHint
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (controller.error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                _error(controller.error!, firebase),
                                style: TextStyle(color: colors.error),
                              ),
                            ),
                          FilledButton(
                            onPressed: controller.busy ? null : _submit,
                            child: Text(_creating ? s.createAccount : s.signIn),
                          ),
                          TextButton(
                            onPressed: controller.busy
                                ? null
                                : () => setState(() => _creating = !_creating),
                            child: Text(_creating ? s.signIn : s.createAccount),
                          ),
                          if (capabilities.passwordReset && !_creating)
                            TextButton(
                              onPressed: controller.busy
                                  ? null
                                  : () => controller.sendPasswordReset(
                                      _username.text,
                                    ),
                              child: Text(s.firebasePasswordReset),
                            ),
                          if (controller.passwordResetSent)
                            Semantics(
                              liveRegion: true,
                              child: Text(s.firebaseResetSent),
                            ),
                          if (capabilities.google || showApple)
                            const SizedBox(height: 12),
                          if (capabilities.google)
                            OutlinedButton(
                              onPressed: controller.busy
                                  ? null
                                  : controller.signInWithGoogle,
                              child: Text(s.firebaseGoogle),
                            ),
                          if (showApple)
                            OutlinedButton.icon(
                              icon: const Icon(Icons.apple),
                              onPressed: controller.busy
                                  ? null
                                  : controller.signInWithApple,
                              label: Text(s.firebaseApple),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            firebase ? s.firebaseNotice : s.localNotice,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        if (onboarding && controller.error != null)
                          Text(
                            _error(controller.error!, firebase),
                            style: TextStyle(color: colors.error),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _legacyImport(
    AccessController controller,
    AccessStrings s,
    ColorScheme colors,
  ) {
    if (controller.legacyImported) {
      return Semantics(liveRegion: true, child: Text(s.importProfileDone));
    }
    if (!_showImport) {
      return TextButton(
        onPressed: controller.busy
            ? null
            : () => setState(() => _showImport = true),
        child: Text(s.importDeviceProfile),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(s.importProfileInstructions),
        const SizedBox(height: 8),
        TextField(
          controller: _legacyUsername,
          enabled: !controller.busy,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: InputDecoration(labelText: s.username),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _legacyPassword,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          enabled: !controller.busy,
          decoration: InputDecoration(labelText: s.password),
        ),
        if (controller.legacyError case final error?)
          Text(_error(error, false), style: TextStyle(color: colors.error)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: controller.busy
              ? null
              : () async {
                  await controller.importLegacyProfile(
                    _legacyUsername.text,
                    _legacyPassword.text,
                  );
                  if (mounted) _legacyPassword.clear();
                },
          child: Text(s.importProfileAction),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (widget.controller.busy) return;
    final action = _creating
        ? widget.controller.createAccount
        : widget.controller.signIn;
    await action(_username.text, _password.text);
    if (mounted && widget.controller.status != AccessStatus.signedOut) {
      _password.clear();
    }
  }
}
