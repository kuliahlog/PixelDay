import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/editor/editor_page.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/main_mock.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';

class _ControlledListGateway implements JournalGateway {
  _ControlledListGateway({required this.delegate, required this.pendingRead});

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

void main() {
  group('FE06 independent calendar & session regressions', () {
    testWidgets(
      'today loads the correct year before choosing editor or detail',
      (tester) async {
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 5),
        );
        period.selectMonth(2025, 12);
        await tester.pumpWidget(
          PixelDayMockApp(startAuthenticated: true, periodController: period),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Catat hari ini'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Jurnal'), findsOneWidget);
        expect(find.text('Bertemu teman'), findsOneWidget);
      },
    );

    testWidgets('foreground clock crosses midnight on New Year', (
      tester,
    ) async {
      var now = DateTime(2026, 12, 31, 23, 59, 55);
      final period = PeriodController(nowProvider: () => now);
      await tester.pumpWidget(
        PixelDayMockApp(startAuthenticated: true, periodController: period),
      );
      await tester.pumpAndSettle();
      now = DateTime(2027, 1, 1);
      await tester.pump(const Duration(seconds: 6));
      expect(period.todayIso, '2027-01-01');
    });
    testWidgets(
      'app resume past midnight refreshes today without shifting old entries',
      (tester) async {
        var now = DateTime(2026, 12, 21, 23, 55);
        final period = PeriodController(nowProvider: () => now);
        final navigation = AppNavigation();

        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            navigation: navigation,
            periodController: period,
          ),
        );
        await tester.pumpAndSettle();

        // Before midnight: 2026-12-22 is future and disabled.
        await tester.tap(
          find.byKey(const Key('day_pixel_2026-12-22')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(find.byType(EditorPage), findsNothing);
        expect(find.text('Tambah jurnal'), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key('day_pixel_2026-12-05')),
            matching: find.text('S'),
          ),
          findsOneWidget,
        );

        // Cross midnight and resume app.
        now = DateTime(2026, 12, 22, 0, 5);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();

        expect(period.todayIso, '2026-12-22');
        // Old entry stays on 2026-12-05.
        expect(
          find.descendant(
            of: find.byKey(const Key('day_pixel_2026-12-05')),
            matching: find.text('S'),
          ),
          findsOneWidget,
        );

        // 2026-12-22 is now enabled and opens editor for that exact date.
        await tester.tap(find.byKey(const Key('day_pixel_2026-12-22')));
        await tester.pumpAndSettle();
        expect(find.byType(EditorPage), findsOneWidget);
        expect(find.text('Tambah jurnal'), findsOneWidget);
        expect(find.text('22 Desember 2026'), findsOneWidget);
      },
    );

    testWidgets(
      'leap day 29 Februari 2024 can be created and opened in detail',
      (tester) async {
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA))..clear();

        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            periodController: period,
            journalDatabase: db,
            journalStore: store,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tahun'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Tahun sebelumnya'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Tahun sebelumnya'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('year_pixel_2024-02-29')), findsOneWidget);
        expect(find.byKey(const Key('year_pixel_2024-04-31')), findsNothing);

        await tester.tap(find.byKey(const Key('year_month_row_2024_2')));
        await tester.pumpAndSettle();

        await store.create(
          JournalDraft(
            entryDate: '2024-02-29',
            mood: 'sad',
            title: 'Hari kabisat',
            body: 'Catatan empat tahunan.',
            activity: 'Jalan sore',
            energy: 4,
          ),
        );
        await tester.pumpAndSettle();

        final leapDay = find.byKey(const Key('day_pixel_2024-02-29'));
        expect(
          find.descendant(of: leapDay, matching: find.text('D')),
          findsOneWidget,
        );

        await tester.tap(leapDay);
        await tester.pumpAndSettle();

        expect(find.text('29 Februari 2024'), findsOneWidget);
        expect(find.text('Sedih'), findsOneWidget);
        expect(find.text('Hari kabisat'), findsOneWidget);
        expect(find.text('Catatan empat tahunan.'), findsOneWidget);
        expect(find.text('Jalan sore'), findsOneWidget);
        expect(find.text('4 / 5'), findsOneWidget);
      },
    );

    testWidgets(
      'moving an entry across years keeps ID and updates both year calendars',
      (tester) async {
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );
        final db = MockJournalDatabase(today: () => period.today);
        final store = JournalStore(db.forAccount(demoA))..clear();

        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            periodController: period,
            journalDatabase: db,
            journalStore: store,
          ),
        );
        await tester.pumpAndSettle();

        final original = store.byId('seed-2026-12-05')!;
        final updated = await store.update(
          original.id,
          JournalDraft(
            entryDate: '2025-12-31',
            mood: original.mood,
            title: original.title,
            body: original.body,
            activity: original.activity,
            energy: original.energy,
          ),
        );
        expect(updated.id, original.id);

        period.selectMonth(2026, 12);
        await store.loadYear(2026);
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byKey(const Key('day_pixel_2026-12-05')),
            matching: find.text('–'),
          ),
          findsOneWidget,
        );

        period.selectMonth(2025, 12);
        await store.loadYear(2025);
        await tester.pumpAndSettle();

        final targetPixel = find.byKey(const Key('day_pixel_2025-12-31'));
        expect(
          find.descendant(of: targetPixel, matching: find.text('S')),
          findsOneWidget,
        );

        await tester.tap(targetPixel);
        await tester.pumpAndSettle();
        expect(find.text('31 Desember 2025'), findsOneWidget);
        expect(find.text('Bertemu teman'), findsOneWidget);
      },
    );

    testWidgets(
      'stale slow GET from demo-a does not populate demo-b calendar after logout (N04)',
      (tester) async {
        final slowDemoAGate = Completer<void>();
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );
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
            journalGatewayBuilder: (userId) {
              if (userId == demoA) {
                return _ControlledListGateway(
                  delegate: db.forAccount(demoA),
                  pendingRead: slowDemoAGate,
                );
              }
              return db.forAccount(userId);
            },
            confirmLogout: (_) async => true,
          ),
        );
        // Let restore() start demo-a's slow GET without waiting for the completer.
        await tester.pump();
        await tester.pump();

        // Logout while demo-a GET is still pending.
        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(navigation.navigatorKey.currentState!.canPop(), isFalse);
        expect(await navigation.navigatorKey.currentState!.maybePop(), isFalse);

        // Sign in as empty demo-b.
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

        // Complete the old demo-a GET; demo-b MUST remain empty.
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
      },
    );

    for (final size in [
      const Size(320, 640),
      const Size(390, 844),
      const Size(800, 900),
    ]) {
      testWidgets(
        'renders Calendar, Detail, and Profile with 1.3x text and reduced motion at ${size.width.toInt()}x${size.height.toInt()} (N05)',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );

          await tester.pumpWidget(
            PixelDayMockApp(
              startAuthenticated: true,
              nowProvider: () => DateTime(2026, 12, 21),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Year view.
          await tester.tap(find.text('Tahun'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Back to Month view -> Detail.
          await tester.tap(find.text('Bulan'));
          await tester.pumpAndSettle();
          final targetDay = find.byKey(const Key('day_pixel_2026-12-05'));
          await tester.ensureVisible(targetDay);
          await tester.pumpAndSettle();
          await tester.tap(targetDay);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.pageBack();
          await tester.pumpAndSettle();

          // Profile.
          await tester.tap(find.text('Profil'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
