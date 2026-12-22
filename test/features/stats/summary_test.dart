import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/stats/stats_page.dart';
import 'package:pixelday/features/stats/summary.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:provider/provider.dart';

void main() {
  final entries = journalSeed[demoA]!;
  test('lima batang sesuai PRD dan hari kosong tidak masuk penyebut', () {
    final summary = summarize(entries, '2026-12-01', '2026-12-21');
    expect(summary.counts.values, [2, 1, 1, 0, 1]);
    expect(summary.total, 5);
    expect(summary.topCodes, ['happy']);
    expect(summary.percent('happy'), 40);
  });

  test('seri inklusif, satu hari dan rentang kosong', () {
    for (final (start, end) in [
      ('2026-11-01', '2026-11-30'),
      ('2026-12-02', '2026-12-05'),
    ]) {
      final result = summarize(entries, start, end);
      expect(result.topCodes, ['happy', 'normal', 'tired']);
      expect(result.counts.values.reduce((a, b) => a + b), result.total);
      expect(result.total, 3);
      expect(result.percent('normal'), 33);
    }
    final empty = summarize(entries, '2026-12-04', '2026-12-04');
    expect(empty.total, 0);
    expect(empty.topCodes, isEmpty);
    expect(empty.percent('happy'), 0);
    expect(summarize(entries, '2026-12-02', '2026-12-02').total, 1);
  });

  test('tolak terbalik, lintas bulan, dan tanggal mendatang', () {
    for (final end in ['2026-12-01', '2027-01-01', '2026-12-22']) {
      expect(
        () => summarize(entries, '2026-12-02', end, today: demoToday),
        throwsArgumentError,
      );
    }
  });

  testWidgets('jam mundur: pulihkan filter dan bulan yang menjadi mendatang', (
    tester,
  ) async {
    var today = demoToday;
    final period = PeriodController(nowProvider: () => today)
      ..setDateRange('2026-12-02', '2026-12-05');
    final store = JournalStore(MockJournalDatabase().forAccount(demoA));
    await store.loadYear(2026);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: period),
        ],
        child: MaterialApp(
          home: Scaffold(body: StatsPage(openDetail: (_) async {})),
        ),
      ),
    );
    expect(find.text('3 hari tercatat'), findsOneWidget);
    today = DateTime(2026, 12, 4);
    period.refreshToday();
    await tester.pumpAndSettle();
    expect(period.hasCustomRange, isFalse);
    expect(find.text('3 hari tercatat'), findsOneWidget);
    today = DateTime(2026, 11, 30);
    period.refreshToday();
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('3 hari tercatat'), findsOneWidget);
  });

  testWidgets(
    'filter UI, Reset dan navigasi bulan tidak memotong daftar store',
    (tester) async {
      final period = PeriodController(nowProvider: () => demoToday);
      final store = JournalStore(MockJournalDatabase().forAccount(demoA));
      await store.loadYear(2026);
      final opened = <String>[];
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: store),
            ChangeNotifierProvider.value(value: period),
          ],
          child: MaterialApp(
            theme: PixelDayTheme.light(),
            home: Scaffold(
              body: StatsPage(openDetail: (id) async => opened.add(id)),
            ),
          ),
        ),
      );
      expect(find.text('5 hari tercatat'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(5));
      await tester.tap(find.text('Filter tanggal'));
      await tester.pumpAndSettle();
      for (final (index, day) in [(0, 2), (1, 5)]) {
        await tester.tap(find.byType(DropdownButtonFormField<int>).at(index));
        await tester.pumpAndSettle();
        if (index == 1) {
          await tester.scrollUntilVisible(
            find.text('$day'),
            -180,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('$day').last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.text('3 hari tercatat'), findsOneWidget);
      expect(find.textContaining('Senang, Biasa, Lelah'), findsOneWidget);
      expect(
        store.entries.where((e) => e.entryDate.startsWith('2026-12')),
        hasLength(5),
      );
      await tester.scrollUntilVisible(find.text('Hari biasa'), 220);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hari biasa'));
      await tester.pumpAndSettle();
      expect(opened, [store.byDate('2026-12-02')!.id]);
      expect(period.hasCustomRange, isTrue);
      period.setDateRange('2026-12-04', '2026-12-04');
      await tester.pumpAndSettle();
      expect(find.text('Belum ada jurnal di rentang ini.'), findsOneWidget);
      expect(find.textContaining('Paling sering'), findsNothing);
      await tester.ensureVisible(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('5 hari tercatat'), findsOneWidget);
      period.setDateRange('2026-12-02', '2026-12-05');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      expect(period.hasCustomRange, isFalse);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('3 hari tercatat'), findsOneWidget);
    },
  );
}
