import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

class _StuckInference implements InferenceClient {
  final started = Completer<void>();
  int calls = 0;

  @override
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  }) {
    calls++;
    if (calls == 1) {
      started.complete();
      return Completer<String>().future;
    }
    return Future.value('{"reply":"Ready","move":""}');
  }

  @override
  Future<ModelStatus> prepare() async => ModelStatus.ready;
  @override
  Future<ModelStatus> status() async => ModelStatus.ready;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'cancelled queued and active requests settle even if backend hangs',
    () async {
      final inference = _StuckInference();
      final coach = LocalCoach(inference, 'rules');
      Future<CoachReply> ask(InferenceCancellation token) => coach.analyze(
        language: 'English',
        position: const {},
        question: 'Explain',
        recentChat: const [],
        candidateMoves: const {},
        cancellation: token,
      );
      final active = InferenceCancellation();
      final queued = InferenceCancellation();
      final first = expectLater(
        ask(active).timeout(const Duration(milliseconds: 200)),
        throwsStateError,
      );
      await inference.started.future;
      final second = expectLater(
        ask(queued).timeout(const Duration(milliseconds: 200)),
        throwsStateError,
      );
      queued.cancel();
      await second;
      active.cancel();
      await first;
      expect(
        (await ask(
          InferenceCancellation(),
        ).timeout(const Duration(milliseconds: 200))).reply,
        'Ready',
      );
      expect(inference.calls, 2);
    },
  );
  test('timed out generation releases the queue', () async {
    final inference = _StuckInference();
    final coach = LocalCoach(
      inference,
      'rules',
      inferenceTimeout: const Duration(milliseconds: 50),
    );
    Future<CoachReply> ask() => coach.analyze(
      language: 'English',
      position: const {},
      question: 'Explain',
      recentChat: const [],
      candidateMoves: const {},
    );
    await expectLater(ask(), throwsA(isA<TimeoutException>()));
    expect((await ask()).reply, 'Ready');
    expect(inference.calls, 2);
  });
  test('device timeout cancels a backend that never responds', () async {
    const channel = MethodChannel('org.example.poketmaister/on_device_ai');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final cancelled = <String>[];
    String? requestId;
    messenger.setMockMethodCallHandler(channel, (call) {
      if (call.method == 'cancel') {
        cancelled.add(call.arguments as String);
        return Future<void>.value();
      }
      requestId = call.arguments['requestId'] as String;
      return Completer<String>().future;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final model = DeviceInference(timeout: const Duration(milliseconds: 50));
    await expectLater(
      model.generate('hello', const {}),
      throwsA(isA<TimeoutException>()),
    );
    expect(cancelled, [requestId]);
  }, testOn: 'vm');
  test('hung native status and preparation settle and retry', () async {
    const channel = MethodChannel('org.example.poketmaister/on_device_ai');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String, int>{};
    messenger.setMockMethodCallHandler(channel, (call) {
      calls.update(call.method, (count) => count + 1, ifAbsent: () => 1);
      if (calls[call.method] == 1) return Completer<String>().future;
      return Future.value('ready');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final model = DeviceInference(timeout: const Duration(milliseconds: 20));
    expect(
      await model.status().timeout(const Duration(milliseconds: 100)),
      ModelStatus.unavailable,
    );
    expect(await model.status(), ModelStatus.ready);
    expect(
      await model.prepare().timeout(const Duration(milliseconds: 100)),
      ModelStatus.unavailable,
    );
    expect(await model.prepare(), ModelStatus.ready);
  }, testOn: 'vm');
}
