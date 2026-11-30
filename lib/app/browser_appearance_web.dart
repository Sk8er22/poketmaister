import 'dart:js_interop';

@JS('poketmaisterSetAppearance')
external JSFunction? get _setAppearance;

void setBrowserAppearance(String appearance) {
  _setAppearance?.callAsFunction(null, appearance.toJS);
}
