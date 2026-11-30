import 'package:flutter/services.dart';

const _channel = MethodChannel('org.example.poketmaister/on_device_ai');

Future<String> deviceStatus(Map<String, Object> config) =>
    _status('status', config);
Future<String> prepareDevice(Map<String, Object> config) =>
    _status('prepare', config);

Future<String> _status(String method, Map<String, Object> config) async {
  try {
    return await _channel.invokeMethod<String>(method, config) ?? 'unavailable';
  } on MissingPluginException {
    return 'unavailable';
  }
}

Future<String> generateOnDevice(
  String requestId,
  String prompt,
  String schema,
) async =>
    await _channel.invokeMethod<String>('generate', {
      'requestId': requestId,
      'prompt': prompt,
      'schema': schema,
    }) ??
    (throw StateError('The on-device model returned an empty result.'));

Future<void> cancelGeneration(String requestId) =>
    _channel.invokeMethod<void>('cancel', requestId);
