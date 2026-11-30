import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';

class CoachActivation extends StatelessWidget {
  const CoachActivation({
    super.key,
    required this.studio,
    this.inSettings = false,
    this.inline = false,
  });

  final StudioController studio;
  final bool inSettings;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final connection = studio.connection;
    final systemManaged =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    final status = switch (connection) {
      CoachConnection.unknown => inSettings ? s.modelUnchecked : null,
      CoachConnection.checking => s.modelChecking,
      CoachConnection.ready => inSettings ? s.modelConnected : null,
      CoachConnection.available => inSettings ? s.modelAvailable : null,
      CoachConnection.downloadable =>
        systemManaged ? s.modelAppleWaiting : s.modelDownloadRequired,
      CoachConnection.downloading => s.modelDownloading,
      CoachConnection.disabled => s.modelAppleDisabled,
      CoachConnection.unavailable =>
        kIsWeb ? s.modelWebUnavailable : s.modelUnavailable,
      CoachConnection.configurationRequired => s.modelConfigurationRequired,
    };
    final action = switch (connection) {
      CoachConnection.available || CoachConnection.unknown => (
        label: s.modelEnable,
        run: studio.prepareModel,
      ),
      CoachConnection.downloadable when !systemManaged => (
        label: s.modelDownload,
        run: studio.prepareModel,
      ),
      CoachConnection.disabled ||
      CoachConnection.downloadable ||
      CoachConnection.downloading ||
      CoachConnection.unavailable => (
        label: s.modelRetry,
        run: studio.checkConnection,
      ),
      _ => null,
    };
    if (inline) {
      if (connection == CoachConnection.ready ||
          (status == null && action == null)) {
        return const SizedBox.shrink();
      }
      return IconButton(
        tooltip: action?.label ?? status ?? s.modelEnable,
        onPressed: studio.modelActionInProgress ? null : action?.run,
        icon: Icon(
          action == null ? Icons.info_outline_rounded : Icons.memory_rounded,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (status != null) Semantics(liveRegion: true, child: Text(status)),
        if (action != null && !studio.modelActionInProgress)
          OutlinedButton(onPressed: action.run, child: Text(action.label)),
      ],
    );
  }
}
