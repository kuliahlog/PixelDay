import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/stats/summary.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class MoodBars extends StatelessWidget {
  const MoodBars({super.key, required this.summary});

  final Summary summary;

  @override
  Widget build(BuildContext context) {
    final leaders = summary.topCodes
        .map((code) => MoodStyle.fromCode(code).label)
        .join(', ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(
              '${summary.total} hari tercatat',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            for (final mood in MoodStyle.values) _bar(context, mood),
            if (leaders.isNotEmpty) ...[
              const Divider(height: 1),
              Text(
                'Paling sering: $leaders · ${summary.counts[summary.topCodes.first]} dari ${summary.total} hari',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, MoodStyle mood) {
    final count = summary.counts[mood.code]!;
    final detail = '$count hari · ${summary.percent(mood.code)}%';
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${mood.label}, $detail',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                '${mood.emoji}  ${mood.label}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Text(detail),
            ],
          ),
          LinearProgressIndicator(
            minHeight: 12,
            borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
            backgroundColor: PixelDayColors.emptyCell,
            color: mood.color,
            value: summary.total == 0 ? 0 : count / summary.total,
          ),
        ],
      ),
    );
  }
}
