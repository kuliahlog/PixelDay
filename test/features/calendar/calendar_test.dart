import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/features/calendar/calendar_math.dart';
import 'package:pixelday/features/calendar/calendar_page.dart';
import 'package:pixelday/features/calendar/month_grid.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:pixelday/shared/mood/mood_legend.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

void main() {
  group('calendar_math', () {
    test('calculates leap years, year days, and month days accurately', () {
      expect(isLeapYear(2024), isTrue);
      expect(isLeapYear(2025), isFalse);
      expect(isLeapYear(2000), isTrue);
      expect(isLeapYear(1900), isFalse);

      expect(daysInYear(2024), 366);
      expect(daysInYear(2025), 365);

      expect(daysInMonth(2024, 2), 29);
      expect(daysInMonth(2025, 2), 28);
      expect(daysInMonth(2026, 4), 30);
      expect(daysInMonth(2026, 12), 31);

      expect(isValidCalendarDate(2024, 2, 29), isTrue);
      expect(isValidCalendarDate(2025, 2, 29), isFalse);
      expect(isValidCalendarDate(2026, 4, 31), isFalse);
    });

    test('computes Monday-start offset and month cells for December 2026', () {
      // 1 Desember 2026 is Selasa -> offset 1.
      expect(mondayStartOffset(2026, 12), 1);

      final cells = buildMonthCells(2026, 12);
      expect(cells.length % 7, 0);
      expect(cells[0], isNull);
      expect(cells[1], DateTime(2026, 12, 1));
      expect(cells[31], DateTime(2026, 12, 31));
      expect(cells.whereType<DateTime>().length, 31);
    });

    test('detects future calendar dates without UTC shifting', () {
      final today = DateTime(2026, 12, 21);
      expect(isFutureCalendarDate(DateTime(2026, 12, 22), today), isTrue);
      expect(isFutureCalendarDate(DateTime(2026, 12, 21), today), isFalse);
      expect(isFutureCalendarDate(DateTime(2026, 12, 20), today), isFalse);
    });
  });

  group('CalendarPage month view (U03)', () {
    testWidgets(
      'renders December 2026 states, handles taps, disables future dates, and reacts to store',
      (tester) async {
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA));
        await store.loadYear(2026);

        final openedEditor = <String>[];
        final openedDetail = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: PixelDayTheme.light(),
            home: Scaffold(
              body: CalendarPage(
                period: period,
                store: store,
                openEditor: (date, {id}) async {
                  openedEditor.add(date);
                },
                openDetail: (id) async {
                  openedDetail.add(id);
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        for (final label in ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']) {
          expect(find.text(label), findsOneWidget);
        }

        // Recorded pixel: 5 Des 2026 (happy).
        final recordedFinder = find.byKey(const Key('day_pixel_2026-12-05'));
        expect(recordedFinder, findsOneWidget);
        final recordedSemantics = tester.getSemantics(recordedFinder);
        expect(
          recordedSemantics.label,
          contains('5 Desember 2026, Senang, buka jurnal'),
        );
        final happyColor = MoodStyle.fromCode('happy').color;
        expect(
          find.descendant(
            of: recordedFinder,
            matching: find.text('S'),
          ),
          findsOneWidget,
        );
        final recordedContainer = tester
            .widgetList<Container>(
              find.descendant(
                of: recordedFinder,
                matching: find.byType(Container),
              ),
            )
            .where((c) => c.decoration is BoxDecoration)
            .first;
        expect((recordedContainer.decoration as BoxDecoration).color, happyColor);

        await tester.tap(recordedFinder);
        await tester.pumpAndSettle();
        expect(openedDetail, ['seed-2026-12-05']);

        // Empty pixel: 4 Des 2026.
        final emptyFinder = find.byKey(const Key('day_pixel_2026-12-04'));
        expect(
          find.descendant(of: emptyFinder, matching: find.text('–')),
          findsOneWidget,
        );
        await tester.tap(emptyFinder);
        await tester.pumpAndSettle();
        expect(openedEditor, ['2026-12-04']);

        // Future pixel: 22 Des 2026 is disabled.
        final futureFinder = find.byKey(const Key('day_pixel_2026-12-22'));
        expect(tester.getSemantics(futureFinder).label, contains('22 Desember 2026'));
        await tester.tap(futureFinder, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(openedEditor, ['2026-12-04']);
        expect(openedDetail, ['seed-2026-12-05']);

        // Today pixel has primary border and primary button says Catat hari ini.
        final todayFinder = find.byKey(const Key('day_pixel_2026-12-21'));
        final todayContainer = tester
            .widgetList<Container>(
              find.descendant(
                of: todayFinder,
                matching: find.byType(Container),
              ),
            )
            .where((c) => c.decoration is BoxDecoration)
            .first;
        final todayBorder =
            (todayContainer.decoration as BoxDecoration).border as Border;
        expect(todayBorder.top.color, PixelDayColors.primary);
        expect(find.text('Catat hari ini'), findsOneWidget);

        await tester.tap(find.text('Catat hari ini'));
        await tester.pumpAndSettle();
        expect(openedEditor, ['2026-12-04', '2026-12-21']);

        // Adding today's entry updates pixel and button to Lihat hari ini.
        final created = await store.create(
          JournalDraft(
            entryDate: '2026-12-21',
            mood: 'angry',
            title: 'Uji hari ini',
            body: 'Cerita uji.',
            activity: 'Ngoding',
            energy: 3,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lihat hari ini'), findsOneWidget);
        expect(
          find.descendant(of: todayFinder, matching: find.text('M')),
          findsOneWidget,
        );
        await tester.tap(find.text('Lihat hari ini'));
        await tester.pumpAndSettle();
        expect(openedDetail.last, created.id);
      },
    );

    testWidgets('shows empty month message while keeping MonthGrid visible', (
      tester,
    ) async {
      final period = PeriodController(
        nowProvider: () => DateTime(2026, 12, 21),
      );
      final db = MockJournalDatabase(today: () => period.today);
      final store = JournalStore(db.forAccount(demoB));
      await store.loadYear(2026);

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: Scaffold(
            body: CalendarPage(
              period: period,
              store: store,
              openEditor: (date, {id}) async {},
              openDetail: (id) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MonthGrid), findsOneWidget);
      expect(
        find.text(
          'Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('failed year load shows StatePanel instead of stale year entries', (
      tester,
    ) async {
      final period = PeriodController(
        nowProvider: () => DateTime(2026, 12, 21),
      );
      final db = MockJournalDatabase(today: () => period.today);
      final gateway = db.forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: Scaffold(
            body: CalendarPage(
              period: period,
              store: store,
              openEditor: (date, {id}) async {},
              openDetail: (id) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      gateway.failNextRead = true;
      period.selectMonth(2025, 12);
      await store.loadYear(2025);
      await tester.pumpAndSettle();

      expect(find.byType(MonthGrid), findsNothing);
      expect(find.text('Gagal memuat data jurnal.'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });
  });

  group('CalendarPage year view (U07)', () {
    testWidgets(
      'renders 12x31 grid, omits invalid dates, and opens February 29 2024',
      (tester) async {
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA));
        await store.loadYear(2026);

        final openedEditor = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: PixelDayTheme.light(),
            home: Scaffold(
              body: CalendarPage(
                period: period,
                store: store,
                openEditor: (date, {id}) async {
                  openedEditor.add(date);
                },
                openDetail: (id) async {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tahun'));
        await tester.pumpAndSettle();

        for (final short in [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'Mei',
          'Jun',
          'Jul',
          'Agu',
          'Sep',
          'Okt',
          'Nov',
          'Des',
        ]) {
          expect(find.text(short), findsOneWidget);
        }
        expect(find.byType(MoodLegend), findsOneWidget);

        // Next year button disabled at 2026.
        final nextYearButton = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_right),
        );
        expect(nextYearButton.onPressed, isNull);

        // Navigate to 2025 (non-leap).
        await tester.tap(find.byTooltip('Tahun sebelumnya'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('year_pixel_2025-02-29')), findsNothing);
        expect(find.byKey(const Key('year_pixel_2025-04-31')), findsNothing);

        // Navigate to 2024 (leap).
        await tester.tap(find.byTooltip('Tahun sebelumnya'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('year_pixel_2024-02-29')), findsOneWidget);
        expect(find.byKey(const Key('year_pixel_2024-04-31')), findsNothing);

        // Tap February row -> switch to monthly view on Februari 2024.
        await tester.tap(find.byKey(const Key('year_month_row_2024_2')));
        await tester.pumpAndSettle();

        expect(find.text('Februari 2024'), findsOneWidget);
        final leapDay = find.byKey(const Key('day_pixel_2024-02-29'));
        expect(leapDay, findsOneWidget);
        await tester.tap(leapDay);
        await tester.pumpAndSettle();
        expect(openedEditor, ['2024-02-29']);
      },
    );
  });

  group('CalendarPage responsive (N05)', () {
    for (final size in [
      const Size(320, 640),
      const Size(390, 844),
      const Size(800, 900),
    ]) {
      testWidgets(
        'renders Month and Year views without overflow at ${size.width.toInt()}x${size.height.toInt()} with 1.3x text',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final period = PeriodController(
            nowProvider: () => DateTime(2026, 12, 21),
          );
          final db = MockJournalDatabase(today: () => period.today);
          final store = JournalStore(db.forAccount(demoA));
          await store.loadYear(2026);

          await tester.pumpWidget(
            MaterialApp(
              theme: PixelDayTheme.light(),
              home: Scaffold(
                body: CalendarPage(
                  period: period,
                  store: store,
                  openEditor: (date, {id}) async {},
                  openDetail: (id) async {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Tahun'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}

