import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/about/about_page.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/profile/member_card.dart';
import 'package:pixelday/features/profile/profile_page.dart';
import 'package:pixelday/features/profile/team_data.dart';
import 'package:pixelday/main_mock.dart';
import 'package:pixelday/shared/dialogs/confirm_dialog.dart';

void main() {
  group('team_data', () {
    test('contains verified NPMs and local asset paths for Ridwan and Radit', () {
      expect(teamMembers.length, 2);
      expect(teamMembers[0].name, 'Ridwan Hakim Ramadhan');
      expect(teamMembers[0].npm, '714240050');
      expect(teamMembers[0].photoAsset, 'assets/team/ridwan.png');
      expect(teamMembers[1].name, 'Radit');
      expect(teamMembers[1].npm, '714240041');
      expect(teamMembers[1].photoAsset, 'assets/team/radit.png');

      expect(teamMemberNames, ['Ridwan Hakim Ramadhan', 'Radit']);
    });
  });

  group('ProfilePage and MemberCard (U10)', () {
    testWidgets('displays both team members, NPMs, roles, and opens About', (
      tester,
    ) async {
      var aboutOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: Scaffold(
            body: ProfilePage(
              activeAccountEmail: 'demo-a@pixelday.app',
              openAbout: () async {
                aboutOpened = true;
              },
              onLogout: () async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ridwan Hakim Ramadhan'), findsOneWidget);
      expect(find.text('NPM 714240050'), findsOneWidget);
      expect(find.text('Radit'), findsOneWidget);
      expect(find.text('NPM 714240041'), findsOneWidget);
      expect(find.byType(MemberCard), findsNWidgets(2));
      expect(find.byType(Image), findsNWidgets(2));
      expect(find.textContaining('demo-a@pixelday.app'), findsOneWidget);

      await tester.tap(find.text('Tentang PixelDay'));
      await tester.pumpAndSettle();
      expect(aboutOpened, isTrue);
    });

    testWidgets(
      'renders long member names cleanly at 320x640 with 1.3x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        const longMembers = <TeamMember>[
          TeamMember(
            name: 'Nama Lengkap Mahasiswa Sangat Panjang Sekali Untuk Pengujian',
            npm: '714240050',
            role: 'Pengembang Kerangka, Sesi, Kalender Piksel, Detail, dan Profil',
            photoAsset: 'assets/team/ridwan.png',
          ),
          TeamMember(
            name: 'Anggota Tim Kedua Dengan Nama Panjang Tanpa Terpotong Overflow',
            npm: '714240041',
            role: 'Pengembang Kontrak, Store, Editor, Statistik, dan Tentang',
            photoAsset: 'assets/team/radit.png',
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: PixelDayTheme.light(),
            home: Scaffold(
              body: ProfilePage(
                members: longMembers,
                openAbout: () async {},
                onLogout: () async {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.text(
            'Nama Lengkap Mahasiswa Sangat Panjang Sekali Untuk Pengujian',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('falls back to initials when avatar asset fails to load', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: const Scaffold(
            body: MemberCard(
              member: TeamMember(
                name: 'Ridwan Hakim Ramadhan',
                npm: '714240050',
                role: 'Frontend',
                photoAsset: 'assets/team/missing.png',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RH'), findsOneWidget);
    });

    testWidgets(
      'app flow: Profil -> Tentang -> back keeps session; cancel/confirm logout (U02, U10)',
      (tester) async {
        await tester.pumpWidget(
          PixelDayMockApp(
            startAuthenticated: true,
            nowProvider: () => DateTime(2026, 12, 21),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        expect(find.text('Ridwan Hakim Ramadhan'), findsOneWidget);
        expect(find.text('Radit'), findsOneWidget);

        // Open About and verify app layer passes both team names.
        await tester.tap(find.text('Tentang PixelDay'));
        await tester.pumpAndSettle();
        expect(find.byType(AboutPage), findsOneWidget);
        expect(find.text('Tentang'), findsOneWidget);
        expect(find.text('PixelDay'), findsOneWidget);
        expect(find.text('Versi 1.0.0+1'), findsOneWidget);
        expect(find.text('Ridwan Hakim Ramadhan'), findsOneWidget);
        expect(find.text('Radit'), findsOneWidget);

        // Back returns to Profil with session still active.
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Profil Tim'), findsOneWidget);

        // Cancel logout keeps session active.
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();
        expect(find.byType(ConfirmDialog), findsOneWidget);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(find.text('Profil Tim'), findsOneWidget);

        // Confirm logout logs out to LoginPage.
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
      },
    );
  });
}

