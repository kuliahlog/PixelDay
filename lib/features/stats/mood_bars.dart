import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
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
    return PixelCard(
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                PixelMoodIcon(moodCode: summary.topCodes.first, size: 24),
                const SizedBox(width: PixelDaySpacing.sm),
                Expanded(
                  child: Text(
                    'Paling sering: $leaders · ${summary.counts[summary.topCodes.first]} dari ${summary.total} hari',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ],
        ],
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
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PixelMoodIcon(moodCode: mood.code, size: 24),
                  const SizedBox(width: PixelDaySpacing.sm),
                  Text(
                    mood.label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
              Text(detail),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
              border: Border.all(
                color: PixelDayColors.pixelBorder,
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PixelDayRadius.yearPixel),
              child: LinearProgressIndicator(
                minHeight: 12,
                backgroundColor: PixelDayColors.emptyCell,
                color: mood.color,
                value: summary.total == 0 ? 0 : count / summary.total,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
