import 'dart:js_interop';

@JS('poketmaisterLocalAI')
external JSObject? get _api;

@JS('poketmaisterLocalAI.status')
external JSPromise<JSString> _status(JSAny? config);

@JS('poketmaisterLocalAI.prepare')
external JSPromise<JSString> _prepare(JSAny? config);

@JS('poketmaisterLocalAI.generate')
external JSPromise<JSString> _generate(
  JSString requestId,
  JSString prompt,
  JSString schema,
);

@JS('poketmaisterLocalAI.cancel')
external void _cancel(JSString requestId);

Future<String> deviceStatus(Map<String, Object> config) async => _api == null
    ? 'unavailable'
    : (await _status(config.jsify()).toDart).toDart;

Future<String> prepareDevice(Map<String, Object> config) async => _api == null
    ? 'unavailable'
    : (await _prepare(config.jsify()).toDart).toDart;

Future<String> generateOnDevice(
  String requestId,
  String prompt,
  String schema,
) async {
  if (_api == null) throw StateError('The browser adapter is unavailable.');
  return (await _generate(
    requestId.toJS,
    prompt.toJS,
    schema.toJS,
  ).toDart).toDart;
}

Future<void> cancelGeneration(String requestId) async {
  if (_api != null) _cancel(requestId.toJS);
}
