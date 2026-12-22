import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/shared/mood/mood_legend.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

/// Nama berasal dari sumber yang sama dengan Profil, versi dari build aplikasi.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.teamNames, required this.version});

  final List<String> teamNames;
  final String version;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang')),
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
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 5,
                    children: [
                      for (final mood in MoodStyle.values)
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: mood.color,
                            borderRadius: BorderRadius.circular(
                              PixelDayRadius.pixel,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    'PixelDay',
                    style: text.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const Text(
                    'Satu hari, satu warna, satu cerita.',
                    textAlign: TextAlign.center,
                  ),
                  const Text(
                    'Catat suasana hati, aktivitas, dan energi setiap hari. '
                    'Lihat pola harianmu lewat kalender piksel dan statistik bulanan.',
                  ),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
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
