import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/main_mock.dart';

void main() {
  group('PeriodController', () {
    test('initializes to injected local reference date', () {
      final controller = PeriodController(
        nowProvider: () => DateTime(2026, 12, 21, 23, 59),
      );

      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 12);
      expect(controller.activeMonthLabel, 'Desember 2026');
      expect(controller.today, DateTime(2026, 12, 21));
      expect(controller.todayIso, '2026-12-21');
      expect(controller.canGoNextMonth, isFalse);
      expect(controller.hasCustomRange, isFalse);
    });

    test('rejects future and invalid months without notifying listeners', () {
      final controller = PeriodController(
        nowProvider: () => DateTime(2026, 12, 21),
      );
      var notifications = 0;
      controller.addListener(() => notifications++);

      expect(controller.canSelectMonth(2027, 1), isFalse);
      expect(controller.canSelectMonth(2026, 0), isFalse);
      expect(controller.canSelectMonth(2026, 13), isFalse);

      controller.selectMonth(2027, 1);
      controller.selectMonth(2026, 0);
      controller.selectMonth(2026, 13);

      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 12);
      expect(notifications, 0);
    });

    test('navigates across year boundaries and stops at current month', () {
      final controller = PeriodController(
        nowProvider: () => DateTime(2026, 12, 21),
      );

      controller.selectMonth(2026, 1);
      expect(controller.activeMonthLabel, 'Januari 2026');

      controller.previousMonth();
      expect(controller.activeYear, 2025);
      expect(controller.activeMonth, 12);
      expect(controller.activeMonthLabel, 'Desember 2025');

      controller.nextMonth();
      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 1);

      controller.goToToday();
      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 12);
      expect(controller.canGoNextMonth, isFalse);

      controller.nextMonth();
      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 12);
    });

    test('manages custom date range and clears it on month change or logout', () {
      final controller = PeriodController(
        nowProvider: () => DateTime(2026, 12, 21),
      );

      expect(controller.setDateRange('2026-12-02', '2026-12-05'), isTrue);
      expect(controller.hasCustomRange, isTrue);
      expect(controller.filterStartDate, '2026-12-02');
      expect(controller.filterEndDate, '2026-12-05');

      // Invalid ranges: reversed, future, cross-month, invalid calendar date.
      expect(controller.setDateRange('2026-12-05', '2026-12-02'), isFalse);
      expect(controller.setDateRange('2026-12-01', '2026-12-22'), isFalse);
      expect(controller.setDateRange('2026-11-30', '2026-12-02'), isFalse);
      expect(controller.setDateRange('2026-02-29', '2026-02-29'), isFalse);

      controller.resetRange();
      expect(controller.hasCustomRange, isFalse);
      expect(controller.filterStartDate, isNull);
      expect(controller.filterEndDate, isNull);

      expect(controller.setDateRange('2026-12-01', '2026-12-04'), isTrue);
      controller.selectMonth(2026, 11);
      expect(controller.hasCustomRange, isFalse);

      expect(controller.setDateRange('2026-11-01', '2026-11-03'), isTrue);
      controller.resetForLogout();
      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 12);
      expect(controller.hasCustomRange, isFalse);
    });

    test('refreshToday updates today without shifting an older browsed month', () {
      var now = DateTime(2026, 12, 21, 23, 55);
      final controller = PeriodController(nowProvider: () => now);
      controller.selectMonth(2026, 11);

      now = DateTime(2026, 12, 22, 0, 5);
      controller.refreshToday();

      expect(controller.todayIso, '2026-12-22');
      expect(controller.activeYear, 2026);
      expect(controller.activeMonth, 11);
    });
  });

  group('PixelDayTheme', () {
    test('uses Material 3 and exact PRD core colors', () {
      final theme = PixelDayTheme.light();

      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFFAF9FD));
      expect(theme.colorScheme.primary, const Color(0xFF57409A));
      expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
      expect(theme.colorScheme.onSurface, const Color(0xFF27243B));
      expect(theme.colorScheme.error, const Color(0xFFA52B37));
      expect(PixelDayColors.emptyCell, const Color(0xFFECEBF2));
    });
  });

  group('AppShell and AppNavigation', () {
    testWidgets('preserves active month across Kalender and Statistik tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        PixelDayMockApp(
          startAuthenticated: true,
          nowProvider: () => DateTime(2026, 12, 21),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bagaimana harimu?'), findsOneWidget);
      expect(find.text('Desember 2026'), findsOneWidget);

      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);

      await tester.tap(find.text('Statistik'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);

      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('Oktober 2026'), findsOneWidget);

      await tester.tap(find.text('Kalender'));
      await tester.pumpAndSettle();
      expect(find.text('Oktober 2026'), findsOneWidget);
    });

    testWidgets('opens editor, detail, and about routes with arguments', (
      tester,
    ) async {
      await tester.pumpWidget(
        PixelDayMockApp(
          startAuthenticated: true,
          nowProvider: () => DateTime(2026, 12, 21),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Catat hari ini'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah jurnal'), findsOneWidget);
      expect(find.text('21 Desember 2026'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('day_pixel_2026-12-05')));
      await tester.pumpAndSettle();
      expect(find.text('Bertemu teman'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tentang PixelDay'));
      await tester.pumpAndSettle();
      expect(find.text('Tentang'), findsOneWidget);
      expect(find.text('PixelDay'), findsOneWidget);
      expect(find.text('Versi 1.2.0+3'), findsOneWidget);
    });

    testWidgets(
      'logout clears back stack and resets period so back cannot reopen private routes',
      (tester) async {
        final navigation = AppNavigation();
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );

        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            navigation: navigation,
            periodController: period,
            confirmLogout: (_) async => true,
          ),
        );
        await tester.pumpAndSettle();

        // Browse an older month and visit a private route before logging out.
        await tester.tap(find.byTooltip('Bulan sebelumnya'));
        await tester.pumpAndSettle();
        expect(period.activeMonthLabel, 'November 2026');

        await tester.tap(find.text('Catat hari ini'));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(AppShell), findsNothing);
        expect(period.activeMonthLabel, 'Desember 2026');
        expect(navigation.navigatorKey.currentState!.canPop(), isFalse);

        final popped = await navigation.navigatorKey.currentState!.maybePop();
        await tester.pumpAndSettle();
        expect(popped, isFalse);
        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(AppShell), findsNothing);
      },
    );

    for (final testCase in <({Size size, bool expectRail})>[
      (size: const Size(320, 640), expectRail: false),
      (size: const Size(390, 844), expectRail: false),
      (size: const Size(800, 900), expectRail: true),
    ]) {
      testWidgets(
        'renders all tabs without overflow at ${testCase.size.width.toInt()}x${testCase.size.height.toInt()} with 1.3x text',
        (tester) async {
          tester.view.physicalSize = testCase.size;
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(
            PixelDayMockApp(
              startAuthenticated: true,
              nowProvider: () => DateTime(2026, 12, 21),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.byType(NavigationRail),
            testCase.expectRail ? findsOneWidget : findsNothing,
          );
          expect(
            find.byType(NavigationBar),
            testCase.expectRail ? findsNothing : findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Statistik'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Profil'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
