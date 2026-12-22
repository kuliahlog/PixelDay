// Peluncur uji mandiri: flutter run -t test/features/journal/demo_radit.dart
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/about/about_page.dart';
import 'package:pixelday/features/editor/editor_page.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/stats/stats_page.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final gateway = MockJournalDatabase().forAccount(demoA);
  final store = JournalStore(gateway);
  await store.loadYear(2026);
  runApp(
    demoApp(store, PeriodController(nowProvider: () => demoToday), gateway),
  );
}

Widget demoApp(
  JournalStore store,
  PeriodController period,
  MockJournalGateway gateway,
) {
  final navigation = AppNavigation();
  final routes = AppRoutes(
    navigation: navigation,
    shellBuilder: (_) => Scaffold(
      appBar: AppBar(
        title: const Text('Uji Radit'),
        actions: [
          IconButton(
            tooltip: 'Tambah 4 Desember',
            icon: const Icon(Icons.add),
            onPressed: () => navigation.openEditor('2026-12-04'),
          ),
          IconButton(
            tooltip: 'Gagalkan GET sekali',
            icon: const Icon(Icons.cloud_off_outlined),
            onPressed: () => gateway.failNextRead = true,
          ),
          IconButton(
            tooltip: 'Tentang',
            onPressed: navigation.openAbout,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: StatsPage(
        openDetail: navigation.openDetail,
        openEditor: navigation.openEditor,
      ),
    ),
    editorBuilder: (context, args) => EditorPage(
      date: args.date,
      id: args.id,
      onSaved: (_) => Navigator.popUntil(context, (route) => route.isFirst),
    ),
    aboutBuilder: (_) => const AboutPage(
      teamNames: ['Anggota Contoh A', 'Anggota Contoh B'],
      version: '1.0.0+1',
    ),
    // Pengganti callback Detail selama FE04 belum tersedia di main.
    detailBuilder: (context, args) {
      final entry = store.byId(args.id);
      return Scaffold(
        appBar: AppBar(title: const Text('Detail simulasi')),
        body: entry == null
            ? const Text('Entri tidak tersedia')
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(entry.title),
                  Text(entry.entryDate),
                  OutlinedButton(
                    onPressed: () =>
                        navigation.openEditor(entry.entryDate, id: args.id),
                    child: const Text('Ubah'),
                  ),
                  FilledButton(
                    onPressed: () async {
                      final approved = await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: const Text('Hapus entri uji?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialog),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(dialog, true),
                              child: const Text('Konfirmasi'),
                            ),
                          ],
                        ),
                      );
                      if (approved != true || !context.mounted) return;
                      final result = await store.remove(args.id);
                      if (result.id != null && context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Hapus'),
                  ),
                ],
              ),
      );
    },
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: store),
      ChangeNotifierProvider.value(value: period),
    ],
    child: MaterialApp(
      theme: PixelDayTheme.light(),
      debugShowCheckedModeBanner: false,
      navigatorKey: navigation.navigatorKey,
      onGenerateRoute: routes.onGenerateRoute,
    ),
  );
}
