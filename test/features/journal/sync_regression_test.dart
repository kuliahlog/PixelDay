import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/editor/editor_page.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/stats/mood_bars.dart';
import 'package:pixelday/features/stats/summary.dart';
import 'package:pixelday/main_mock.dart' show PixelDayMockApp;
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:provider/provider.dart';

import 'demo_radit.dart' show demoApp, integratedDemo, seedLeapYear;

void main() {
  late MockJournalGateway gateway;
  late JournalStore store;
  late PeriodController period;

  setUp(() async {
    gateway = MockJournalDatabase().forAccount(demoA);
    store = JournalStore(gateway);
    period = PeriodController(nowProvider: () => demoToday);
    await store.loadYear(2026);
  });

  Summary chart(WidgetTester tester) =>
      tester.widget<MoodBars>(find.byType(MoodBars)).summary;

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openEdit(WidgetTester tester) async {
    await tester.pumpWidget(demoApp(store, period, gateway));
    await tester.scrollUntilVisible(find.text('Bertemu teman'), 240);
    await tap(tester, 'Bertemu teman');
    await tap(tester, 'Ubah');
    await tap(tester, 'Lelah');
  }

  testWidgets('FE02: logout saat GET tertunda lalu pulihkan akun kosong', (
    tester,
  ) async {
    final storage = InMemorySessionStorage(initialSessionId: demoA);
    final database = MockJournalDatabase();
    final navigation = AppNavigation();
    await tester.pumpWidget(
      PixelDayMockApp(
        navigation: navigation,
        sessionStorage: storage,
        journalGatewayBuilder: (id) =>
            id == demoA ? gateway : database.forAccount(id),
        journalStore: store,
        periodController: period,
      ),
    );
    await tester.pumpAndSettle();
    expect(store.entries, hasLength(8));
    period.setDateRange('2026-12-02', '2026-12-05');
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    gateway.delay = const Duration(seconds: 10);
    final pending = store.retry();
    await tap(tester, 'Keluar');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Keluar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(navigation.navigatorKey.currentState!.canPop(), isFalse);
    expect(period.hasCustomRange, isFalse);
    expect(store.entries, isEmpty);
    final session = tester
        .element(find.byType(LoginPage))
        .read<SessionController>();
    await storage.writeSessionId(demoB);
    await session.restore();
    await tester.pumpAndSettle();
    expect(session.currentUserId, demoB);
    expect(store.loadState, JournalLoadState.ready);
    await tester.pump(const Duration(seconds: 10));
    await pending;
    expect(store.entries, isEmpty);
  });

  testWidgets('FE12: dari piksel kosong sampai grafik 50% dan hapus', (
    tester,
  ) async {
    await tester.pumpWidget(integratedDemo());
    await tester.pumpAndSettle();
    final pixel = find.byKey(const Key('day_pixel_2026-12-04'));
    final journals = tester.element(pixel).read<JournalStore>();

    Future<void> openDay() async {
      await tester.ensureVisible(pixel);
      await tester.pumpAndSettle();
      await tester.tap(pixel);
      await tester.pumpAndSettle();
    }

    await openDay();
    await tap(tester, 'Marah');
    for (final (index, value) in [
      'Jalan sore',
      'Hujan turun saat pulang',
      'Jalan kaki',
    ].indexed) {
      await tester.enterText(find.byType(TextFormField).at(index), value);
    }
    await tap(tester, '3');
    await tap(tester, 'Simpan');
    final created = journals.byDate('2026-12-04')!;
    expect(created.mood, 'angry');
    expect(
      find.descendant(of: pixel, matching: find.text('M')),
      findsOneWidget,
    );
    await tap(tester, 'Statistik');
    expect(chart(tester).total, 6);
    expect(chart(tester).counts['angry'], 1);
    await tap(tester, 'Kalender');
    await openDay();
    await tap(tester, 'Ubah');
    await tap(tester, 'Senang');
    await tap(tester, 'Simpan');
    expect(journals.byDate('2026-12-04')!.id, created.id);
    expect(
      find.descendant(of: pixel, matching: find.text('S')),
      findsOneWidget,
    );
    await tap(tester, 'Statistik');
    expect(chart(tester).percent('happy'), 50);
    final activePeriod = tester
        .element(find.byType(MoodBars))
        .read<PeriodController>();
    activePeriod.setDateRange('2026-12-04', '2026-12-04');
    await tester.pumpAndSettle();
    expect(chart(tester).total, 1);
    await tap(tester, 'Kalender');
    await openDay();
    await tap(tester, 'Hapus');
    await tap(tester, 'Batal');
    expect(journals.byId(created.id), isNotNull);
    expect(activePeriod.hasCustomRange, isTrue);
    await tap(tester, 'Hapus');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Hapus'),
      ),
    );
    await tester.pumpAndSettle();
    expect(journals.byId(created.id), isNull);
    expect(activePeriod.hasCustomRange, isFalse);
    await tap(tester, 'Statistik');
    expect(chart(tester).total, 5);
    expect(chart(tester).percent('happy'), 40);
  });

  testWidgets('N03: GET awal gagal, retry, bulan kosong tanpa pemenang', (
    tester,
  ) async {
    gateway.failNextRead = true;
    period.selectMonth(2025, 12);
    await store.loadYear(2025);
    await tester.pumpWidget(demoApp(store, period, gateway));
    expect(find.text('Gagal memuat jurnal 2025.'), findsOneWidget);
    expect(find.byType(MoodBars), findsNothing);
    await tap(tester, 'Coba lagi');
    expect(chart(tester).total, 0);
    expect(chart(tester).topCodes, isEmpty);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(5));
    expect(find.text('Tambah jurnal'), findsOneWidget);
  });

  testWidgets(
    'N03: simpan terkonfirmasi, dua GET gagal, retry tanpa PATCH kedua',
    (tester) async {
      await openEdit(tester);
      gateway.failNextRead = true;
      await tap(tester, 'Simpan');
      expect(
        find.text('Jurnal tersimpan. Muat ulang kalender.'),
        findsOneWidget,
      );
      expect(find.text('Simpan'), findsNothing);
      gateway.failNextRead = true;
      await tap(tester, 'Muat ulang');
      expect(store.hasStaleData, isTrue);
      await tap(tester, 'Muat ulang');
      expect(gateway.writeCount, 1);
      expect(gateway.readCount, 4);
      expect(chart(tester).counts['tired'], 2);
      expect(store.entries, hasLength(8));
    },
  );

  for (final failure in MockWriteFailure.values) {
    testWidgets('N03: $failure, periksa sebelum mencoba ulang', (tester) async {
      await openEdit(tester);
      gateway.nextWriteFailure = failure;
      await tap(tester, 'Simpan');
      expect(find.text('Simpan'), findsNothing);
      await tap(tester, 'Periksa jurnal');
      expect(gateway.writeCount, 1);
      if (failure == MockWriteFailure.timeoutBeforeCommit) {
        expect(find.text('Bertemu teman'), findsOneWidget);
        expect(store.byDate('2026-12-05')!.mood, 'happy');
        await tap(tester, 'Simpan');
        expect(gateway.writeCount, 2);
      }
      expect(find.byType(EditorPage), findsNothing);
      expect(chart(tester).counts['tired'], 2);
      expect(chart(tester).total, 5);
    });
  }

  testWidgets('bentrok lalu pindah Desember → November: ID dan dua grafik', (
    tester,
  ) async {
    await tester.pumpWidget(demoApp(store, period, gateway));
    final entry = store.byDate('2026-12-05')!;
    JournalDraft move(String date) => JournalDraft.fromJson({
      ...entry.draft.toJson(),
      'entry_date': date,
      'mood': 'tired',
    });
    await store.update(entry.id, move('2026-11-03'));
    expect(store.byId(entry.id), same(entry));
    await store.update(entry.id, move('2026-11-30'));
    await tester.pumpAndSettle();
    expect(chart(tester).counts.values, [1, 1, 1, 0, 1]);
    expect(chart(tester).total, 4);
    expect(store.byDate('2026-12-05'), isNull);
    expect(store.byDate('2026-11-30')!.id, entry.id);
    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(chart(tester).counts.values, [1, 1, 0, 0, 2]);
    expect(chart(tester).total, 4);
    expect(store.entries, hasLength(8));
  });

  testWidgets('N02: 366 entri, 12 bulan, satu GET tahunan', (tester) async {
    await seedLeapYear(gateway);
    await store.loadYear(2024);
    final reads = gateway.readCount;
    period.selectMonth(2024, 1);
    await tester.pumpWidget(demoApp(store, period, gateway));
    var total = 0;
    for (int month = 1; month <= 12; month++) {
      if (month > 1) {
        await tester.tap(find.byTooltip('Bulan berikutnya'));
        await tester.pumpAndSettle();
      }
      final summary = chart(tester);
      expect(summary.total, DateTime(2024, month + 1, 0).day);
      expect(summary.counts.values.reduce((a, b) => a + b), summary.total);
      total += summary.total;
    }
    expect(total, 366);
    expect(gateway.readCount, reads);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('N05: $width dp, teks 1,3×, gerak terbatas, keyboard aktif', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(demoApp(store, period, gateway));
      await tester.tap(find.byTooltip('Tambah 4 Desember'));
      await tester.pumpAndSettle();
      await tap(tester, 'Marah');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
      for (final (index, value) in [
        'Pagi uji',
        'Catatan uji',
        'Latihan',
      ].indexed) {
        final field = find.byType(TextFormField).at(index);
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
      }
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      await tap(tester, '4');
      expect(tester.getBottomRight(find.text('Simpan')).dy, lessThan(360));
      await tester.tap(find.text('Simpan'));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(chart(tester).total, 6);
      expect(chart(tester).counts['angry'], 1);
      expect(gateway.writeCount, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
