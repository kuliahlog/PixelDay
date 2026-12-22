import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/editor/editor_page.dart';
import 'package:pixelday/features/editor/validators.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:provider/provider.dart';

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

  Future<void> open(WidgetTester tester, {String? id}) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: period),
        ],
        child: MaterialApp(
          theme: PixelDayTheme.light(),
          home: const Scaffold(body: Text('Asal')),
          routes: {'/edit': (_) => EditorPage(date: '2026-12-04', id: id)},
          initialRoute: '/edit',
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('batas enam field dan tanggal lokal', () {
    expect(Validators.date('2024-02-29', demoToday), isNull);
    expect(Validators.date('2026-12-22', demoToday), isNotNull);
    expect(Validators.date('2025-02-29', demoToday), isNotNull);
    expect(Validators.mood(null), isNotNull);
    expect(Validators.energy(0), isNotNull);
    expect(Validators.energy(6), isNotNull);
    expect(Validators.title('   '), isNotNull);
    expect(Validators.title(' 😄${'a' * 79} '), isNull);
    expect(Validators.body('a' * 2001), isNotNull);
    expect(Validators.activity('a' * 101), isNotNull);
  });

  testWidgets('validasi, pilihan tunggal dan dua ketukan hanya satu POST', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih suasana hatimu.'), findsOneWidget);
    expect(find.text('Pilih tingkat energi 1–5.'), findsOneWidget);
    expect(gateway.writeCount, 0);
    await tapVisible(tester, 'Senang');
    await tapVisible(tester, 'Marah');
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    for (final (i, text) in ['  Sore  ', 'Di taman.', 'Bermain'].indexed) {
      await tester.enterText(find.byType(TextFormField).at(i), text);
    }
    await tapVisible(tester, '3');
    gateway.delay = const Duration(milliseconds: 50);
    await tester.tap(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(gateway.writeCount, 1);
    final entry = store.byDate('2026-12-04')!;
    expect(entry.title, 'Sore');
    expect(entry.mood, 'angry');
    expect(entry.energy, 3);
    expect(find.text('Asal'), findsOneWidget);
  });

  testWidgets(
    'bentrok menjaga draf dan kedua entri; pindah tanggal menjaga ID',
    (tester) async {
      final original = store.byDate('2026-12-05')!;
      final other = store.byDate('2026-12-03');
      await open(tester, id: original.id);
      expect(find.text(original.title), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Draf baru');
      for (final day in [3, 4]) {
        await tapVisible(
          tester,
          day == 3 ? '5 Desember 2026' : '3 Desember 2026',
        );
        await tester.tap(find.text('$day').last);
        await tester.tap(find.text('Pilih'));
        await tester.pumpAndSettle();
        await tapVisible(tester, 'Simpan');
        if (day == 3) {
          expect(find.textContaining('Sudah ada jurnal'), findsOneWidget);
          expect(store.byId(original.id), same(original));
          expect(store.byDate('2026-12-03'), same(other));
          expect(find.text('Draf baru'), findsOneWidget);
        }
      }
      expect(store.byDate('2026-12-05'), isNull);
      expect(store.byDate('2026-12-04')!.id, original.id);
    },
  );

  testWidgets('kembali menanyakan draf yang berubah dan bisa dibatalkan', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, 'Lelah');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Batal');
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Buang');
    expect(find.text('Asal'), findsOneWidget);
    expect(gateway.writeCount, 0);
  });
}

Future<void> tapVisible(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
