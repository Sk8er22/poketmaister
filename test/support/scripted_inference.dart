import 'package:poketmaister/data/inference/device_inference.dart';

class ScriptedInference implements InferenceClient {
  ScriptedInference(this.complete, {this.result = ModelStatus.ready});

  final String Function(String prompt, Map<String, Object?> schema) complete;
  final ModelStatus result;
  final prompts = <String>[];
  int preparations = 0;

  @override
  Future<ModelStatus> status() async => result;

  @override
  Future<ModelStatus> prepare() async {
    preparations++;
    return result;
  }

  @override
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    prompts.add(prompt);
    return complete(prompt, schema);
  }
}
