import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PixelDayApp());
}

class PixelDayApp extends StatelessWidget {
  const PixelDayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PixelDay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF57409A),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF9FD),
      ),
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PixelDay',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF27243B),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'A Year in Pixels',
                  style: TextStyle(
                    fontSize: 20,
                    color: Color(0xFF57409A),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Kerangka awal proyek siap digunakan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF27243B),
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
