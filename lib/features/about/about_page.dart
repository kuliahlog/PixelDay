import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_legend.dart';

/// Nama berasal dari sumber yang sama dengan Profil, versi dari build aplikasi.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.teamNames, required this.version});

  final List<String> teamNames;
  final String version;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? const Padding(
                padding: EdgeInsets.all(8),
                child: PixelBackButton(),
              )
            : null,
        title: const Text('Tentang'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PixelDayBreakpoints.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  const Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: PixelDaySpacing.md,
                    runSpacing: PixelDaySpacing.sm,
                    children: [
                      PixelCalendarLogo(size: 52),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'PixelDay',
                            style: TextStyle(
                              fontFamily: PixelDayFonts.display,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              height: 1.05,
                              color: PixelDayColors.textPrimary,
                              shadows: [
                                Shadow(
                                  color: PixelDayColors.pixelShadow,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'A YEAR IN PIXELS',
                            style: TextStyle(
                              fontFamily: PixelDayFonts.display,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.2,
                              color: PixelDayColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Text(
                    'Satu hari, satu warna, satu cerita.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: PixelDayFonts.display,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: PixelDayColors.primary,
                    ),
                  ),
                  const Text(
                    'Catat suasana hati, aktivitas, dan energi setiap hari. '
                    'Lihat pola harianmu lewat kalender piksel dan statistik bulanan.',
                    textAlign: TextAlign.center,
                  ),
                  PixelCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Text('Membaca kalender', style: text.titleLarge),
                        const Text(
                          'Warna dan huruf pada piksel menunjukkan suasana hati. '
                          'Tanda “–” berarti belum ada cerita.',
                        ),
                        const MoodLegend(),
                        const Text(
                          'Ketuk tanggal kosong hingga hari ini untuk menulis. '
                          'Ketuk piksel berwarna untuk membaca atau mengubah cerita.',
                        ),
                      ],
                    ),
                  ),
                  Text('Versi $version', style: text.labelLarge),
                  Text('Dibuat oleh', style: text.titleLarge),
                  for (final name in teamNames)
                    Text(name, style: text.bodyLarge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
