import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/features/about/about_page.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/calendar/day_pixel.dart';
import 'package:pixelday/features/detail/journal_detail.dart';
import 'package:pixelday/features/editor/editor_page.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/stats/mood_bars.dart';
import 'package:pixelday/features/stats/stats_page.dart';
import 'package:pixelday/main_mock.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:pixelday/shared/dialogs/confirm_dialog.dart';

class _ControlledListGateway implements JournalGateway {
  _ControlledListGateway({
    required this.delegate,
    required this.pendingRead,
  });

  final JournalGateway delegate;
  final Completer<void> pendingRead;

  @override
  Future<List<JournalEntry>> listYear(int year) async {
    final snapshot = await delegate.listYear(year);
    await pendingRead.future;
    return snapshot;
  }

  @override
  Future<JournalEntry> create(JournalDraft draft) => delegate.create(draft);

  @override
  Future<JournalEntry> update(String id, JournalDraft draft) =>
      delegate.update(id, draft);

  @override
  Future<String> remove(String id) => delegate.remove(id);
}

Future<void> _tapLabel(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _fillAndSaveDec4Angry(WidgetTester tester) async {
  final dec4 = find.byKey(const Key('day_pixel_2026-12-04'));
  await tester.ensureVisible(dec4);
  await tester.pumpAndSettle();
  await tester.tap(dec4);
  await tester.pumpAndSettle();

  expect(find.byType(EditorPage), findsOneWidget);
  expect(find.text('Tambah jurnal'), findsOneWidget);
  expect(find.text('4 Desember 2026'), findsOneWidget);

  await _tapLabel(tester, 'Marah');
  await tester.enterText(find.byType(TextFormField).at(0), 'Jalan sore');
  await tester.enterText(
    find.byType(TextFormField).at(1),
    'Hujan turun saat pulang',
  );
  await tester.enterText(find.byType(TextFormField).at(2), 'Jalan kaki');
  await _tapLabel(tester, '3');
  await _tapLabel(tester, 'Simpan');
}

int _filledPixelCount(WidgetTester tester) => tester
    .widgetList<DayPixel>(find.byType(DayPixel))
    .where((pixel) => pixel.entry != null)
    .length;

void main() {
  group('Joint FE06 + FE12 integration via PixelDayMockApp', () {
    testWidgets(
      'Scenario 1: login demo-a, add Dec 4 Marah, verify Detail, edit to Senang, verify Statistik 50%',
      (tester) async {
        final period = PeriodController(nowProvider: () => demoToday);
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA))..clear();

        await tester.pumpWidget(
          PixelDayMockApp(
            periodController: period,
            journalDatabase: db,
            journalStore: store,
            sessionStorage: InMemorySessionStorage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'demo-a@pixelday.app',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'pixelday123',
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();

        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        expect(_filledPixelCount(tester), 5);
        expect(
          find.descendant(
            of: find.byKey(const Key('day_pixel_2026-12-05')),
            matching: find.text('S'),
          ),
          findsOneWidget,
        );

        await _fillAndSaveDec4Angry(tester);

        expect(find.byType(EditorPage), findsNothing);
        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        expect(find.text('Jurnal tersimpan.'), findsOneWidget);
        // Biarkan SnackBar selesai sebelum mengetuk tombol Simpan berikutnya di bawah layar.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(_filledPixelCount(tester), 6);
        final dec4 = find.byKey(const Key('day_pixel_2026-12-04'));
        expect(
          find.descendant(of: dec4, matching: find.text('M')),
          findsOneWidget,
        );

        final createdId = store.byDate('2026-12-04')!.id;

        await tester.ensureVisible(dec4);
        await tester.pumpAndSettle();
        await tester.tap(dec4);
        await tester.pumpAndSettle();

        expect(find.byType(JournalDetail), findsOneWidget);
        expect(find.text('4 Desember 2026'), findsOneWidget);
        expect(find.text('Marah'), findsOneWidget);
        expect(find.text('Jalan sore'), findsOneWidget);
        expect(find.text('Hujan turun saat pulang'), findsOneWidget);
        expect(find.text('Jalan kaki'), findsOneWidget);
        expect(find.text('3 / 5'), findsOneWidget);

        await _tapLabel(tester, 'Ubah');
        expect(find.byType(EditorPage), findsOneWidget);
        expect(find.text('Ubah jurnal'), findsOneWidget);

        await _tapLabel(tester, 'Senang');
        await _tapLabel(tester, 'Simpan');

        expect(find.byType(EditorPage), findsNothing);
        expect(find.byType(JournalDetail), findsNothing);
        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        expect(store.byDate('2026-12-04')!.id, createdId);
        expect(
          find.descendant(of: dec4, matching: find.text('S')),
          findsOneWidget,
        );

        await _tapLabel(tester, 'Statistik');
        expect(find.byType(StatsPage), findsOneWidget);
        expect(find.text('6 hari tercatat'), findsOneWidget);
        final summary = tester.widget<MoodBars>(find.byType(MoodBars)).summary;
        expect(summary.total, 6);
        expect(summary.counts['happy'], 3);
        expect(summary.percent('happy'), 50);
        expect(find.textContaining('50%'), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario 2: cancel/confirm delete, filter 2-5 Des vs Kalender, edit/delete from Statistik clears filter and returns to Kalender',
      (tester) async {
        final period = PeriodController(nowProvider: () => demoToday);
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA))..clear();
        final navigation = AppNavigation();

        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            navigation: navigation,
            periodController: period,
            journalDatabase: db,
            journalStore: store,
          ),
        );
        await tester.pumpAndSettle();

        await _fillAndSaveDec4Angry(tester);
        expect(_filledPixelCount(tester), 6);

        final dec4 = find.byKey(const Key('day_pixel_2026-12-04'));
        await tester.ensureVisible(dec4);
        await tester.pumpAndSettle();
        await tester.tap(dec4);
        await tester.pumpAndSettle();

        // Cancel delete keeps entry and stays on Detail.
        await _tapLabel(tester, 'Hapus');
        expect(find.byType(ConfirmDialog), findsOneWidget);
        await _tapLabel(tester, 'Batal');
        expect(find.byType(JournalDetail), findsOneWidget);
        expect(store.byDate('2026-12-04'), isNotNull);

        // Confirm delete clears Dec 4 and returns to Kalender with 5 pixels.
        await _tapLabel(tester, 'Hapus');
        await tester.tap(
          find.descendant(
            of: find.byType(ConfirmDialog),
            matching: find.text('Hapus'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        expect(
          find.text('Jurnal dihapus. Tanggal ini bisa diisi kembali.'),
          findsOneWidget,
        );
        expect(store.byDate('2026-12-04'), isNull);
        expect(
          find.descendant(of: dec4, matching: find.text('–')),
          findsOneWidget,
        );
        expect(_filledPixelCount(tester), 5);

        // Apply filter 2-5 Des on Statistik; Kalender stays at 5 pixels.
        await _tapLabel(tester, 'Statistik');
        expect(period.setDateRange('2026-12-02', '2026-12-05'), isTrue);
        await tester.pumpAndSettle();
        expect(find.text('3 hari tercatat'), findsOneWidget);

        await _tapLabel(tester, 'Kalender');
        expect(_filledPixelCount(tester), 5);

        await _tapLabel(tester, 'Statistik');
        expect(find.text('3 hari tercatat'), findsOneWidget);

        // Statistik -> Detail -> back keeps active filter.
        await tester.scrollUntilVisible(find.text('Bertemu teman'), 240);
        await _tapLabel(tester, 'Bertemu teman');
        expect(find.byType(JournalDetail), findsOneWidget);
        expect(find.text('5 Desember 2026'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(period.hasCustomRange, isTrue);
        expect(find.text('3 hari tercatat'), findsOneWidget);

        // Statistik -> Detail -> Ubah -> Simpan clears filter & returns to Kalender.
        await tester.scrollUntilVisible(find.text('Bertemu teman'), 240);
        await _tapLabel(tester, 'Bertemu teman');
        await _tapLabel(tester, 'Ubah');
        await _tapLabel(tester, 'Lelah');
        await _tapLabel(tester, 'Simpan');
        expect(period.hasCustomRange, isFalse);
        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        expect(find.text('Desember 2026'), findsOneWidget);
        final dec5 = find.byKey(const Key('day_pixel_2026-12-05'));
        expect(
          find.descendant(of: dec5, matching: find.text('L')),
          findsOneWidget,
        );

        // Statistik -> filter -> Detail -> Hapus clears filter & returns to Kalender.
        await _tapLabel(tester, 'Statistik');
        expect(period.setDateRange('2026-12-02', '2026-12-05'), isTrue);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('Bertemu teman'), 240);
        await _tapLabel(tester, 'Bertemu teman');
        await _tapLabel(tester, 'Hapus');
        await tester.tap(
          find.descendant(
            of: find.byType(ConfirmDialog),
            matching: find.text('Hapus'),
          ),
        );
        await tester.pumpAndSettle();
        expect(period.hasCustomRange, isFalse);
        expect(find.text('Bagaimana harimu?'), findsOneWidget);
        expect(
          find.descendant(of: dec5, matching: find.text('–')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Scenario 3: logout during pending GET then login demo-b leaves Kalender and Statistik empty',
      (tester) async {
        final slowDemoAGate = Completer<void>();
        final period = PeriodController(nowProvider: () => demoToday);
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA))..clear();
        final navigation = AppNavigation();

        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            navigation: navigation,
            periodController: period,
            journalDatabase: db,
            journalStore: store,
            sessionStorage: InMemorySessionStorage(initialSessionId: demoA),
            journalGatewayBuilder: (userId) {
              if (userId == demoA) {
                return _ControlledListGateway(
                  delegate: db.forAccount(demoA),
                  pendingRead: slowDemoAGate,
                );
              }
              return db.forAccount(userId);
            },
          ),
        );
        await tester.pump();
        await tester.pump();

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(ConfirmDialog),
            matching: find.text('Keluar'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(navigation.navigatorKey.currentState!.canPop(), isFalse);
        expect(await navigation.navigatorKey.currentState!.maybePop(), isFalse);

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'demo-b@pixelday.app',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'pixelday123',
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis.',
          ),
          findsOneWidget,
        );

        slowDemoAGate.complete();
        await tester.pumpAndSettle();

        expect(store.entries, isEmpty);
        expect(
          find.descendant(
            of: find.byKey(const Key('day_pixel_2026-12-05')),
            matching: find.text('–'),
          ),
          findsOneWidget,
        );

        await _tapLabel(tester, 'Statistik');
        expect(find.byType(StatsPage), findsOneWidget);
        expect(find.text('0 hari tercatat'), findsOneWidget);
        expect(
          find.text(
            'Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Scenario 4: Profil -> Tentang -> back preserves session and matches team names',
      (tester) async {
        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            nowProvider: () => demoToday,
          ),
        );
        await tester.pumpAndSettle();

        await _tapLabel(tester, 'Profil');
        expect(find.text('Ridwan Hakim Ramadhan'), findsOneWidget);
        expect(find.text('NPM 714240050'), findsOneWidget);
        expect(find.text('Radit'), findsOneWidget);
        expect(find.text('NPM 714240041'), findsOneWidget);

        await _tapLabel(tester, 'Tentang PixelDay');
        expect(find.byType(AboutPage), findsOneWidget);
        expect(find.text('Tentang'), findsOneWidget);
        expect(find.text('PixelDay'), findsOneWidget);
        expect(find.text('Versi 1.2.0+3'), findsOneWidget);
        expect(find.text('Membaca kalender'), findsOneWidget);
        expect(find.text('Ridwan Hakim Ramadhan'), findsOneWidget);
        expect(find.text('Radit'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Profil Tim'), findsOneWidget);
      },
    );
  });
}
