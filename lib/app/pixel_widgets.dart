import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

/// Kartu bergaya Cozy Pixel: border 2px #27243B, radius 8dp, hard shadow #D9D3EA.
class PixelCard extends StatelessWidget {
  const PixelCard({
    super.key,
    required this.child,
    this.backgroundColor = PixelDayColors.surface,
    this.borderColor = PixelDayColors.pixelBorder,
    this.borderRadius = PixelDayRadius.pixelCard,
    this.shadowOffset = const Offset(0, 3),
    this.padding,
  });

  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final Offset shadowOffset;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = padding == null
        ? child
        : Padding(padding: padding!, child: child);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: PixelDayColors.pixelShadow,
            offset: shadowOffset,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          borderRadius > 2 ? borderRadius - 2 : borderRadius,
        ),
        child: content,
      ),
    );
  }
}

/// Menambahkan hard offset shadow pixel di belakang tombol / kontrol.
class PixelShadowBox extends StatelessWidget {
  const PixelShadowBox({
    super.key,
    required this.child,
    this.borderRadius = PixelDayRadius.pixelControl,
    this.shadowOffset = const Offset(0, 3),
    this.shadowColor = PixelDayColors.pixelShadow,
  });

  final Widget child;
  final double borderRadius;
  final Offset shadowOffset;
  final Color shadowColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: shadowOffset,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Emblem kalender piksel resmi PixelDay dari desain Figma.
class PixelCalendarLogo extends StatelessWidget {
  const PixelCalendarLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size * (135 / 115),
        child: Image.asset(
          'assets/branding/pixelday_icon.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, _, _) => Container(
            decoration: BoxDecoration(
              color: PixelDayColors.surface,
              borderRadius: BorderRadius.circular(PixelDayRadius.pixelControl),
              border: Border.all(color: PixelDayColors.pixelBorder, width: 2),
            ),
            alignment: Alignment.center,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 3,
              runSpacing: 3,
              children: [
                for (final mood in MoodStyle.values)
                  Container(
                    width: size * 0.16,
                    height: size * 0.16,
                    decoration: BoxDecoration(
                      color: mood.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ikon mood pixel tajam (PNG transparan nearest-neighbor).
class PixelMoodIcon extends StatelessWidget {
  const PixelMoodIcon({
    super.key,
    required this.moodCode,
    this.size = 24,
  });

  final String moodCode;
  final double size;

  @override
  Widget build(BuildContext context) {
    final mood = MoodStyle.fromCode(moodCode);
    return ExcludeSemantics(
      child: Image.asset(
        'assets/moods/mood_${mood.code}.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorBuilder: (_, _, _) => Text(mood.emoji),
      ),
    );
  }
}

/// Indikator progres 8 kotak pixel deterministik (aman untuk widget test).
class PixelLoadingBar extends StatelessWidget {
  const PixelLoadingBar({
    super.key,
    this.filledCount = 4,
    this.totalCount = 8,
  });

  final int filledCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memeriksa sesi',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < totalCount; i++) ...[
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: i < filledCount
                    ? PixelDayColors.primary
                    : PixelDayColors.emptyCell,
                borderRadius: BorderRadius.circular(PixelDayRadius.yearPixel),
                border: Border.all(
                  color: i < filledCount
                      ? PixelDayColors.pixelBorder
                      : PixelDayColors.border,
                  width: 2,
                ),
              ),
            ),
            if (i < totalCount - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

/// Tombol kembali kotak bergaya Cozy Pixel untuk AppBar.
/// Menggunakan `BackButton` agar tetap kompatibel dengan `tester.pageBack()` & aksesibilitas.
class PixelBackButton extends StatelessWidget {
  const PixelBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PixelShadowBox(
      shadowOffset: const Offset(0, 2),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: PixelDayColors.surface,
          borderRadius: BorderRadius.circular(PixelDayRadius.pixelControl),
          border: Border.all(
            color: PixelDayColors.pixelBorder,
            width: 2,
          ),
        ),
        child: BackButton(
          onPressed: onPressed,
          color: PixelDayColors.textPrimary,
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(34, 34),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }
}
