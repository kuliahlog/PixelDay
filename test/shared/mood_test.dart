import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/shared/dates/month_picker.dart';
import 'package:pixelday/shared/feedback/async_button.dart';
import 'package:pixelday/shared/feedback/state_panel.dart';
import 'package:pixelday/shared/mood/mood_legend.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

Widget screen(Widget child) => MaterialApp(
  theme: PixelDayTheme.light(),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test('pemetaan PRD, urutan bersama dan kontras teks minimal 4,5:1', () {
    final styles = MoodStyle.values;
    expect(styles.map((s) => s.code), MoodCode.values.map((m) => m.name));
    expect(styles.map((s) => s.marker).join(), 'SNDML');
    expect(styles.map((s) => s.emoji).join(), '😄🙂😢😡😴');
    expect(styles.map((s) => s.color.toARGB32()), [
      0xFFA8E5C1,
      0xFFFFE39B,
      0xFFACD4FF,
      0xFFFFAFAE,
      0xFFCDBBFA,
    ]);
    final foreground = PixelDayColors.textPrimary.computeLuminance();
    for (final style in styles) {
      final ratio =
          (style.color.computeLuminance() + 0.05) / (foreground + 0.05);
      expect(ratio, greaterThanOrEqualTo(4.5));
      expect(MoodStyle.fromCode(style.code), style);
    }
    expect(() => MoodStyle.fromCode('empty'), throwsArgumentError);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('legenda dan pemilih bulan terbaca pada $width dp, teks 1,3×', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final period = PeriodController(nowProvider: () => demoToday);
      await tester.pumpWidget(
        screen(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                MonthPicker(period: period),
                const MoodLegend(),
                const StatePanel(message: 'Memuat jurnal…', loading: true),
              ],
            ),
          ),
        ),
      );
      for (final label in ['Senang', 'Biasa', 'Sedih', 'Marah', 'Lelah']) {
        expect(find.bySemanticsLabel(RegExp(label)), findsOneWidget);
      }
      expect(find.bySemanticsLabel(RegExp('Desember 2026')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'batas bulan depan, lintas tahun, pilihan langsung dan Hari ini',
    (tester) async {
      final period = PeriodController(nowProvider: () => DateTime(2026, 1, 15));
      final selected = <(int, int)>[];
      await tester.pumpWidget(
        screen(
          MonthPicker(
            period: period,
            onChanged: (y, m) => selected.add((y, m)),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Bulan berikutnya'));
      expect(selected, isEmpty);
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('Desember 2025'), findsOneWidget);
      await tester.tap(find.text('Desember 2025'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tahun berikutnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feb'));
      await tester.pumpAndSettle();
      expect(period.activeYear, 2025);
      await tester.tap(find.byTooltip('Tahun sebelumnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feb'));
      await tester.pumpAndSettle();
      expect(find.text('Februari 2025'), findsOneWidget);
      await tester.tap(find.text('Hari ini'));
      await tester.pumpAndSettle();
      expect(selected, [(2025, 12), (2025, 2), (2026, 1)]);
    },
  );

  testWidgets('aksi pemulihan terkunci langsung dan dapat digunakan kembali', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      screen(
        StatePanel(
          message: 'Jurnal tersimpan. Muat ulang kalender.',
          actionLabel: 'Muat ulang',
          onAction: () {
            calls++;
            return pending.future;
          },
        ),
      ),
    );
    await tester.tap(find.text('Muat ulang'));
    await tester.tap(find.text('Muat ulang'));
    await tester.pump();
    expect(calls, 1);
    expect(find.byType(AsyncButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muat ulang'));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('aksi yang selesai setelah halaman ditutup aman', (tester) async {
    final pending = Completer<void>();
    await tester.pumpWidget(
      screen(AsyncButton(label: 'Simpan', onPressed: () => pending.future)),
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpWidget(const SizedBox.shrink());
    pending.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
