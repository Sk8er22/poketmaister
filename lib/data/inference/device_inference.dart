import 'dart:async';
import 'dart:convert';

import 'package:poketmaister/data/inference/device_inference_native.dart'
    if (dart.library.js_interop) 'package:poketmaister/data/inference/device_inference_web.dart'
    as platform;
import 'package:flutter/foundation.dart';

enum ModelStatus {
  ready,
  downloadable,
  downloading,
  disabled,
  unavailable,
  configurationRequired,
}

class InferenceCancellation extends ChangeNotifier {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    notifyListeners();
  }

  void throwIfCancelled() {
    if (_isCancelled) throw StateError('The coaching request was canceled.');
  }
}

const inferenceTimeout = Duration(seconds: 90);

Future<T> boundInference<T>(
  Future<T> operation, {
  InferenceCancellation? cancellation,
  Duration timeout = inferenceTimeout,
  void Function()? onAbort,
}) async {
  cancellation?.throwIfCancelled();
  final cancelled = Completer<T>();
  void cancel() {
    onAbort?.call();
    if (!cancelled.isCompleted) {
      cancelled.completeError(StateError('The coaching request was canceled.'));
    }
  }

  cancellation?.addListener(cancel);
  try {
    return await Future.any([operation, cancelled.future]).timeout(
      timeout,
      onTimeout: () {
        onAbort?.call();
        throw TimeoutException('The coaching request timed out.', timeout);
      },
    );
  } finally {
    cancellation?.removeListener(cancel);
  }
}

abstract interface class InferenceClient {
  Future<ModelStatus> status();
  Future<ModelStatus> prepare();
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  });
}

class DeviceInference implements InferenceClient {
  DeviceInference({this.timeout = inferenceTimeout});

  final Duration timeout;

  static int _nextRequest = 0;

  static const _config = {
    'projectId': String.fromEnvironment('FIREBASE_PROJECT_ID'),
    'apiKey': String.fromEnvironment('FIREBASE_API_KEY'),
    'androidApiKey': String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
    'iosApiKey': String.fromEnvironment('FIREBASE_IOS_API_KEY'),
    'macosApiKey': String.fromEnvironment('FIREBASE_MACOS_API_KEY'),
    'androidAppId': String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    'iosAppId': String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    'macosAppId': String.fromEnvironment('FIREBASE_MACOS_APP_ID'),
    'webAppId': String.fromEnvironment('FIREBASE_WEB_APP_ID'),
    'messagingSenderId': String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    'webAppCheckSiteKey': String.fromEnvironment(
      'FIREBASE_WEB_APP_CHECK_SITE_KEY',
    ),
    'authDomain': String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
    'appCheckDebug':
        kDebugMode && bool.fromEnvironment('FIREBASE_APP_CHECK_DEBUG'),
  };

  @override
  Future<ModelStatus> status() =>
      _boundedStatus(platform.deviceStatus(_platformConfig()));

  @override
  Future<ModelStatus> prepare() =>
      _boundedStatus(platform.prepareDevice(_platformConfig()));

  Future<ModelStatus> _boundedStatus(Future<String> operation) async {
    try {
      return _asStatus(await operation.timeout(timeout));
    } on TimeoutException {
      return ModelStatus.unavailable;
    }
  }

  @override
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    final requestId = '${++_nextRequest}';
    void cancel() {
      unawaited(_cancelRequest(requestId));
    }

    final reply = await boundInference(
      platform.generateOnDevice(requestId, prompt, jsonEncode(schema)),
      cancellation: cancellation,
      timeout: timeout,
      onAbort: cancel,
    );
    cancellation?.throwIfCancelled();
    return reply;
  }

  Future<void> _cancelRequest(String requestId) async {
    try {
      await platform.cancelGeneration(requestId);
    } catch (_) {
      // Cancellation is best effort; the caller must still settle.
    }
  }

  Map<String, Object> _platformConfig() {
    if (kIsWeb) return _config;
    final key = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'androidApiKey',
      TargetPlatform.iOS => 'iosApiKey',
      TargetPlatform.macOS => 'macosApiKey',
      _ => 'apiKey',
    };
    final platformKey = _config[key];
    return {
      ..._config,
      if (platformKey is String && platformKey.isNotEmpty)
        'apiKey': platformKey,
    };
  }

  ModelStatus _asStatus(String value) =>
      ModelStatus.values.asNameMap()[value] ?? ModelStatus.unavailable;
}
