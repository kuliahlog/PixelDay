import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class MoodLegend extends StatelessWidget {
  const MoodLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: PixelDaySpacing.md,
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
                PixelMoodIcon(moodCode: mood.code, size: 28),
                const SizedBox(width: 6),
                Text(
                  mood.marker,
                  style: const TextStyle(
                    fontFamily: PixelDayFonts.display,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PixelDayColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(child: Text(mood.label)),
              ],
            ),
          ),
      ],
    );
  }
}
