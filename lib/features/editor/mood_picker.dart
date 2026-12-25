import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class MoodPicker extends StatelessWidget {
  const MoodPicker({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final mood in MoodStyle.values)
          Builder(
            builder: (context) {
              final selected = mood.code == value;
              final icon = PixelMoodIcon(moodCode: mood.code, size: 36);
              return Semantics(
                selected: selected,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: selected
                        ? mood.color
                        : PixelDayColors.surface,
                    foregroundColor: PixelDayColors.textPrimary,
                    animationDuration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        PixelDayRadius.pixelControl,
                      ),
                    ),
                    side: BorderSide(
                      width: 2,
                      color: selected
                          ? PixelDayColors.primary
                          : PixelDayColors.pixelBorder,
                    ),
                  ),
                  onPressed: () => onChanged(mood.code),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: selected && !reduceMotion
                            ? TweenAnimationBuilder<double>(
                                duration: const Duration(milliseconds: 160),
                                tween: Tween(begin: 0, end: 1),
                                builder: (_, t, child) => Transform.scale(
                                  scale: 1 + 0.18 * (1 - (2 * t - 1).abs()),
                                  child: child,
                                ),
                                child: icon,
                              )
                            : icon,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            const Icon(Icons.check_circle, size: 15),
                            const SizedBox(width: 3),
                          ],
                          Flexible(
                            child: Text(
                              mood.label,
                              style: const TextStyle(
                                fontFamily: PixelDayFonts.display,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
