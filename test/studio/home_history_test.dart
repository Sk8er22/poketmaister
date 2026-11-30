import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/scripted_inference.dart';

// The test fake deliberately models mutable preference storage.
// ignore: must_be_immutable
class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  Completer<void>? delay;
  bool failNext = false;

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    final wait = delay;
    delay = null;
    if (wait != null) await wait.future;
    if (failNext) {
      failNext = false;
      throw StateError('write failed');
    }
    values[key] = value;
  }
}

void main() {
  test(
    'an age band belongs to one account and survives overlapping preference edits',
    () async {
      final prefs = _Preferences();
      final store = StudioStore(prefs);
      final studio = StudioController(
        account: 'account',
        store: store,
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      addTearDown(studio.dispose);
      expect(studio.trailBand, isNull);
      await Future.wait([
        studio.chooseTrailBand(TrailBand.early),
        studio.toggleLive(),
      ]);
      final saved = await store.load('account');
      expect(saved.trailBand, TrailBand.early);
      expect(saved.live, isTrue);
      expect((await store.load('sibling')).trailBand, isNull);
      await studio.chooseTrailBand(TrailBand.older);
      expect((await store.load('account')).trailBand, TrailBand.older);
      final key = prefs.values.keys.single;
      prefs.values[key] = '{"trailBand":"unknown","name":"Sam"}';
      final unknown = await store.load('account');
      expect(unknown.trailBand, isNull);
      expect(unknown.name, 'Sam');
    },
  );

  test(
    'legacy profile import preserves data already written by Firebase user',
    () async {
      final store = StudioStore(_Preferences());
      await store.save('old', const StudioPreferences(name: 'Old device'));
      await store.save(
        'firebase-account',
        const StudioPreferences(name: 'New account'),
      );
      const original = SavedHomeHistory(
        selectedTopic: 'physics',
        topics: {
          'physics': {
            'visible': ['Distance question'],
          },
        },
      );
      await store.saveHomeHistory('old', original);
      await store.importLegacyProfile('old', 'firebase-account');
      await store.importLegacyProfile('old', 'firebase-account');

      expect((await store.load('firebase-account')).name, 'New account');
      expect(
        (await store.loadHomeHistory('firebase-account')).topics,
        original.topics,
      );
      expect((await store.loadHomeHistory('old')).topics, original.topics);
      expect((await store.loadHomeHistory('other')).topics, isEmpty);
    },
  );

  test(
    'restores separate subjects, selection and completed lesson context',
    () async {
      final prefs = _Preferences();
      final store = StudioStore(prefs);
      final calls = <Map<String, dynamic>>[];
      final inference = ScriptedInference((prompt, _) {
        final data =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map<String, dynamic>;
        calls.add(data);
        return jsonEncode({'reply': 'Answer ${data['latestRequest']}'});
      });
      StudioController make(SavedHomeHistory saved) => StudioController(
        account: 'display',
        historyAccount: 'account-1',
        store: store,
        coach: LocalCoach(
          inference,
          'chess',
          topicContexts: const {KnowledgeTopic.math: 'math'},
        ),
        preferences: const StudioPreferences(),
        language: 'English',
        homeHistory: saved,
      );
      final first = make(const SavedHomeHistory());
      await first.prepareModel();
      await first.sendHome('Chess lesson');
      first.selectHomeTopic(KnowledgeTopic.math);
      await first.sendHome('Math lesson', topic: KnowledgeTopic.math);
      first.dispose();
      final saved = await store.loadHomeHistory('account-1');
      final restored = make(saved);
      expect(restored.selectedHomeTopic, KnowledgeTopic.math);
      expect(restored.homeChat.map((e) => e.text), [
        'Math lesson',
        'Answer Math lesson',
      ]);
      expect(restored.homeChatFor(KnowledgeTopic.chess).map((e) => e.text), [
        'Chess lesson',
        'Answer Chess lesson',
      ]);
      await restored.prepareModel();
      await restored.sendHome('Continue', topic: KnowledgeTopic.math);
      expect(calls.last['earlierLesson'], [
        {'role': 'user', 'content': 'Math lesson'},
        {'role': 'assistant', 'content': 'Answer Math lesson'},
      ]);
      expect((await store.loadHomeHistory('other')).topics, isEmpty);
      restored.dispose();
    },
  );

  test(
    'writes serialize, survive failure, and retain only bounded newest entries',
    () async {
      final prefs = _Preferences();
      final store = StudioStore(prefs);
      final studio = StudioController(
        account: 'a',
        store: store,
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'rules'),
        preferences: const StudioPreferences(),
        language: 'English',
      );
      prefs.delay = Completer<void>();
      final gate = prefs.delay!;
      await studio.sendHome('first');
      for (var i = 0; i < 45; i++) {
        await studio.sendHome('message $i');
      }
      studio.dispose();
      gate.complete();
      final history = await store.loadHomeHistory('a');
      final messages = history.topics['chess']!['messages'] as List;
      expect(messages, hasLength(40));
      expect((messages.last as Map)['notice'], 'needsModel');
      expect((messages[messages.length - 2] as Map)['text'], 'message 44');
      prefs.failNext = true;
      await expectLater(
        store.saveHomeHistory('a', const SavedHomeHistory()),
        throwsStateError,
      );
      await store.saveHomeHistory(
        'a',
        const SavedHomeHistory(selectedTopic: 'math'),
      );
      expect((await store.loadHomeHistory('a')).selectedTopic, 'math');
    },
  );

  test(
    'corrupt snapshots fall back safely and malformed entries are ignored',
    () async {
      final prefs = _Preferences();
      final store = StudioStore(prefs);
      prefs.values['poketmaster.home.v1.a'] = '{';
      expect((await store.loadHomeHistory('a')).topics, isEmpty);
      prefs.values['poketmaster.home.v1.a'] = jsonEncode({
        'selectedTopic': 'unknown',
        'topics': {
          'chess': {
            'messages': [
              42,
              {'notice': 'needsModel'},
            ],
            'lessons': [
              {'role': 'user', 'content': 'orphan'},
            ],
          },
        },
      });
      final studio = StudioController(
        account: 'a',
        store: store,
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'rules'),
        preferences: const StudioPreferences(),
        language: 'English',
        homeHistory: await store.loadHomeHistory('a'),
      );
      expect(studio.selectedHomeTopic, KnowledgeTopic.chess);
      expect(studio.homeChat.single.notice, ChatNotice.needsModel);
      studio.dispose();
    },
  );
}
