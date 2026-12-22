import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

/// Bar lima piksel mood resmi PixelDay (selaras dengan layar Tentang).
class PixelDayBrandMark extends StatelessWidget {
  const PixelDayBrandMark({
    super.key,
    this.pixelSize = 20,
    this.spacing = 6,
  });

  final double pixelSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final mood in MoodStyle.values)
            Container(
              width: pixelSize,
              height: pixelSize,
              decoration: BoxDecoration(
                color: mood.color,
                borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
                border: Border.all(
                  color: PixelDayColors.textPrimary.withValues(alpha: 0.06),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

