import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class MoodLegend extends StatelessWidget {
  const MoodLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: PixelDaySpacing.lg,
      runSpacing: PixelDaySpacing.sm,
      children: [
        for (final mood in MoodStyle.values)
          Semantics(
            container: true,
            excludeSemantics: true,
            label: '${mood.marker}, ${mood.label}',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(PixelDaySpacing.xs),
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  decoration: BoxDecoration(
                    color: mood.color,
                    borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
                  ),
                  child: Text(
                    mood.marker,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: PixelDayColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: PixelDaySpacing.sm),
                Flexible(child: Text(mood.label)),
              ],
            ),
          ),
      ],
    );
  }
}
