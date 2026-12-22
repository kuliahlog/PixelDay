import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/about/about_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/profile/profile_page.dart';
import 'package:pixelday/features/profile/team_data.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:provider/provider.dart';

import '../journal/demo_radit.dart' show integratedDemo;

void main() {
  testWidgets('FE05 → FE11: nama, versi, akun dan filter tetap sesuai', (
    tester,
  ) async {
    await tester.pumpWidget(integratedDemo());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    final profile = tester.element(find.byType(ProfilePage));
    final session = profile.read<SessionController>();
    final epoch = session.sessionEpoch;
    final period = profile.read<PeriodController>()
      ..setDateRange('2026-12-02', '2026-12-05');
    expect(session.currentUserId, demoA);
    for (final member in teamMembers) {
      expect(find.text(member.name), findsOneWidget);
    }
    final about = find.text('Tentang PixelDay');
    await tester.ensureVisible(about);
    await tester.tap(about);
    await tester.pumpAndSettle();
    final version = tester.widget<AboutPage>(find.byType(AboutPage)).version;
    expect(
      File('pubspec.yaml').readAsLinesSync(),
      contains('version: $version'),
    );
    expect(find.text('Versi $version'), findsOneWidget);
    for (final member in teamMembers) {
      expect(find.text(member.name), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(session.isCurrentSession(epoch, demoA), isTrue);
    expect(period.filterStartDate, '2026-12-02');
    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('3 hari tercatat'), findsOneWidget);
  });

  testWidgets('Profil → Tentang → kembali pada 320 dp, teks 1,3×', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 560);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final version = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((line) => line.startsWith('version:'))
        .split(':')
        .last
        .trim();
    const names = [
      'Anggota Contoh Pertama',
      'Anggota Contoh Kedua dengan Nama Panjang',
    ];
    final period = PeriodController(nowProvider: () => DateTime(2026, 12, 21))
      ..setDateRange('2026-12-02', '2026-12-05');
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: period,
        child: MaterialApp(
          theme: PixelDayTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        AboutPage(teamNames: names, version: version),
                  ),
                ),
                child: const Text('Profil'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Satu hari, satu warna'), findsOneWidget);
    expect(find.text('Senang'), findsOneWidget);
    expect(find.textContaining('tanggal kosong'), findsOneWidget);
    await tester.ensureVisible(find.text(names.last));
    await tester.pumpAndSettle();
    expect(find.text(names.last).hitTestable(), findsOneWidget);
    expect(find.text('Versi $version'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Profil'), findsOneWidget);
    expect(period.filterStartDate, '2026-12-02');
    expect(tester.takeException(), isNull);
  });
}
