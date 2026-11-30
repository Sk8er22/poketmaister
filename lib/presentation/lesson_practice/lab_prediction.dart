// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';

class LabPrediction extends StatelessWidget {
  const LabPrediction({
    required this.prompt,
    required this.labels,
    required this.selected,
    required this.correct,
    required this.onSelected,
    super.key,
  });

  final String prompt;
  final Map<int, String> labels;
  final int? selected;
  final bool? correct;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(prompt),
        Wrap(
          spacing: 8,
          children: [
            for (final entry in labels.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: selected == entry.key,
                onSelected: (_) => onSelected(entry.key),
              ),
          ],
        ),
        if (selected != null || correct != null)
          Semantics(
            liveRegion: true,
            child: Text(
              selected != null
                  ? s.labPredictionPending
                  : correct!
                  ? s.labPredictionCorrect
                  : s.labPredictionIncorrect,
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
