import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';

import '../journal/demo_radit.dart' show demoApp;

void main() {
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
