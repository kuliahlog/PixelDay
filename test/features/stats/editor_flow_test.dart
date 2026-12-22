import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/calendar/calendar_page.dart';
import 'package:pixelday/features/calendar/day_pixel.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/stats/stats_page.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:provider/provider.dart';

import '../journal/demo_radit.dart' show demoApp;

void main() {
  testWidgets(
    'FE03: filter 3 hari menjaga 5 piksel dan tahun jelajah tidak mengganti bulan aktif',
    (tester) async {
      final gateway = MockJournalDatabase().forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);
      final period = PeriodController(nowProvider: () => demoToday)
        ..setDateRange('2026-12-02', '2026-12-05');
      Future<void> edit(String date, {String? id}) async {}
      Future<void> detail(String id) async {}
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: store),
            ChangeNotifierProvider.value(value: period),
          ],
          child: MaterialApp(
            theme: PixelDayTheme.light(),
            home: AppShell(
              initialTab: AppTab.stats,
              openEditor: edit,
              openDetail: detail,
              openAbout: () async {},
              onLogout: () async {},
              calendarBuilder: (_) => CalendarPage(
                period: period,
                store: store,
                openEditor: edit,
                openDetail: detail,
              ),
              statsBuilder: (_) => StatsPage(openDetail: detail),
            ),
          ),
        ),
      );
      expect(find.text('3 hari tercatat'), findsOneWidget);
      await tester.tap(find.text('Kalender'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<DayPixel>(find.byType(DayPixel))
            .where((pixel) => pixel.entry != null),
        hasLength(5),
      );
      await tester.tap(find.text('Tahun'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tahun sebelumnya'));
      await tester.pumpAndSettle();
      expect(store.year, 2025);
      await tester.tap(find.text('Statistik'));
      await tester.pump();
      await tester.pump();
      expect(store.year, 2026);
      expect(find.text('3 hari tercatat'), findsOneWidget);
      expect(gateway.readCount, 2);
    },
  );
  testWidgets(
    'Statistik → Detail → kembali, edit lalu hapus sejak filter aktif',
    (tester) async {
      final gateway = MockJournalDatabase().forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);
      final period = PeriodController(nowProvider: () => demoToday)
        ..setDateRange('2026-12-02', '2026-12-05');
      await tester.pumpWidget(demoApp(store, period, gateway));

      Future<void> tap(String label) async {
        final target = find.text(label);
        if (label == 'Bertemu teman') {
          await tester.scrollUntilVisible(target, 240);
        } else {
          await tester.ensureVisible(target);
        }
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(find.text('3 hari tercatat'), findsOneWidget);
      await tap('Bertemu teman');
      expect(find.text('5 Desember 2026'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(period.hasCustomRange, isTrue);
      expect(find.text('3 hari tercatat'), findsOneWidget);
      await tap('Bertemu teman');
      await tap('Ubah');
      await tap('Lelah');
      await tap('Simpan');
      expect(period.hasCustomRange, isFalse);
      expect(find.text('5 hari tercatat'), findsOneWidget);
      expect(find.textContaining('Paling sering: Lelah'), findsOneWidget);
      expect(store.byDate('2026-12-05')!.mood, 'tired');

      period.setDateRange('2026-12-02', '2026-12-05');
      await tester.pumpAndSettle();
      await tap('Bertemu teman');
      await tap('Hapus');
      await tap('Batal');
      expect(period.hasCustomRange, isTrue);
      expect(gateway.writeCount, 1);
      await tap('Hapus');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Hapus'),
        ),
      );
      await tester.pumpAndSettle();
      expect(gateway.writeCount, 2);
      expect(period.hasCustomRange, isFalse);
      expect(find.text('4 hari tercatat'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(5));
    },
  );
}
