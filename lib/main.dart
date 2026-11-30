import 'package:poketmaister/app/poketmaister_app.dart';
import 'package:poketmaister/data/access/firebase_access_repository.dart';
import 'package:poketmaister/data/access/local_access_repository.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/access/access_controller.dart';
import 'package:poketmaister/util/dependencies.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final contexts = <KnowledgeTopic, String>{
    for (final topic in KnowledgeTopic.values)
      topic: await rootBundle.loadString(topic.contextAsset),
  };
  Dependencies.registerCoach(contexts);
  final store = getIt<StudioStore>();
  final legacy = LocalAccessRepository();
  runApp(
    PoketmaisterApp(
      access: AccessController(
        await createFirebaseAccessRepository(),
        importLegacy: (account, username, password) async {
          final old = await legacy.verifyCredentials(username, password);
          await store.importLegacyProfile(old.id, account);
        },
      ),
      store: store,
      coach: getIt<LocalCoach>(),
    ),
  );
}
