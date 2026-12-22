// Peluncur uji mandiri: flutter run -t test/features/journal/demo_radit.dart
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/features/about/about_page.dart';
import 'package:pixelday/features/detail/journal_detail.dart';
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
  final period = PeriodController(nowProvider: () => demoToday);
  if (const bool.fromEnvironment('BENCHMARK')) {
    await seedLeapYear(gateway);
    await store.loadYear(2024);
    period.selectMonth(2024, 12);
    runApp(demoApp(store, period, gateway));
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    // Ukur hingga akhir frame Flutter, di luar pemuatan data awal.
    final samples = <int>[];
    for (var month = 1; month <= 12; month++) {
      final timer = Stopwatch()..start();
      period.selectMonth(2024, month);
      await store.loadYear(2024);
      await WidgetsBinding.instance.endOfFrame;
      samples.add(timer.elapsedMicroseconds);
    }
    debugPrint(
      'N02: ${store.entries.length} hari, ${gateway.readCount} GET, µs: $samples',
    );
    return;
  }
  await store.loadYear(2026);
  runApp(demoApp(store, period, gateway));
}

Future<void> seedLeapYear(MockJournalGateway gateway) async {
  for (var i = 0; i < 366; i++) {
    await gateway.create(
      JournalDraft(
        entryDate: formatEntryDate(DateTime(2024, 1, i + 1)),
        mood: MoodCode.values[i % MoodCode.values.length].name,
        title: 'Uji hari ${i + 1}',
        body: 'Uji N02',
        activity: 'Latihan',
        energy: 3,
      ),
    );
  }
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
    detailBuilder: (_, args) => JournalDetail(
      entryId: args.id,
      store: store,
      onEdit: navigation.openEditor,
    ),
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
