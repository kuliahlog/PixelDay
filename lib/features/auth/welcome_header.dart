import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/pixel_landscape.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class WelcomeHeader extends StatefulWidget {
  const WelcomeHeader({super.key, required this.registering});

  final bool registering;

  @override
  State<WelcomeHeader> createState() => _WelcomeHeaderState();
}

class _WelcomeHeaderState extends State<WelcomeHeader> {
  static const tips = [
    'Pilih mood dan tulis cerita harimu.',
    'Satu warna untuk setiap hari di kalender.',
    'Lihat pola mood bulanan di Statistik.',
  ];
  int index = 0;
  double _drag = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    // Android keeps the launch screen visible while Flutter draws its first frame.
    final binding = WidgetsBinding.instance;
    _ready = binding.firstFrameRasterized;
    if (!_ready) {
      binding.waitUntilFirstFrameRasterized.then((_) {
        if (mounted) setState(() => _ready = true);
      });
    }
  }

  void _advance(int step) =>
      setState(() => index = (index + step) % tips.length);

  @override
  void didUpdateWidget(WelcomeHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.registering != oldWidget.registering) index = 0;
  }

  @override
  Widget build(BuildContext context) {
    final registering = widget.registering;
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.height < 690 || registering;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final logoSize = compact ? 48.0 : (screen.height * .094).clamp(60.0, 92.0);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: -40,
          child: CustomPaint(painter: PixelLandscape()),
        ),
        SafeArea(
          bottom: false,
          minimum: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: EdgeInsets.only(
              top: compact ? 12 : 28,
              bottom: compact ? 18 : 26,
            ),
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey(index),
                  tween: Tween(begin: 0, end: _ready || reducedMotion ? 1 : 0),
                  duration: reducedMotion
                      ? Duration.zero
                      : Duration(milliseconds: index == 0 ? 1550 : 900),
                  builder: (context, t, child) {
                    final entrance = Curves.easeOutBack.transform(
                      (t * 3).clamp(0, 1),
                    );
                    return Transform.translate(
                      offset: Offset(0, -12 * (1 - entrance)),
                      child: CustomPaint(
                        foregroundPainter: _CalendarReveal(
                          t,
                          showStats: index == 2,
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: PixelCalendarLogo(size: logoSize),
                ),
                const SizedBox(height: 6),
                Text(
                  'PixelDay',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: PixelDayFonts.display,
                    fontSize: compact ? 36 : 48,
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                    color: PixelDayColors.textPrimary,
                    shadows: const [
                      Shadow(color: Colors.white, offset: Offset(0, 3)),
                    ],
                  ),
                ),
                if (registering)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Satu hari, satu warna, satu cerita.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  _buildTips(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTips(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: (_) => _drag = 0,
      onHorizontalDragUpdate: (event) => _drag += event.primaryDelta ?? 0,
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (_drag.abs() > 28 || speed.abs() > 200) {
          _advance((_drag.abs() > 28 ? _drag : speed) < 0 ? 1 : -1);
        }
      },
      child: Semantics(
        button: true,
        liveRegion: true,
        label: 'Tips ${index + 1} dari ${tips.length}. ${tips[index]}',
        hint: 'Tampilkan tips berikutnya',
        child: InkWell(
          onTap: () => _advance(1),
          borderRadius: BorderRadius.circular(12),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    child: Text(
                      tips[index],
                      key: ValueKey(index),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < tips.length; i++)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == index ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == index
                                ? PixelDayColors.primary
                                : const Color(0xffb4a7ce),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reveal the nine printed cells on the 230 × 270 transparent calendar asset.
class _CalendarReveal extends CustomPainter {
  const _CalendarReveal(this.progress, {required this.showStats});
  final bool showStats;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 230, size.height / 270);
    final paint = Paint()..color = Colors.white;
    if (showStats) {
      canvas.drawRect(const Rect.fromLTWH(45, 95, 140, 140), paint);
      const heights = [115, 68, 88, 37, 55];
      for (var i = 0; i < heights.length; i++) {
        final fraction = Curves.easeOutCubic.transform(
          (progress * 1.8 - i * .2).clamp(0, 1),
        );
        final height = heights[i] * fraction;
        canvas.drawRect(
          Rect.fromLTWH(48 + 28.0 * i, 230 - height, 22, height),
          paint..color = MoodStyle.values[i].color,
        );
      }
      return;
    }
    for (var i = 0; i < 9; i++) {
      final hidden = (1 - (progress * 12 - 1 - i) / 2).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(48 + (i % 3) * 50, 98 + (i ~/ 3) * 50, 34, 34 * hidden),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CalendarReveal oldDelegate) =>
      showStats != oldDelegate.showStats || progress != oldDelegate.progress;
}
