import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_gate.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/main_mock.dart';
import 'package:pixelday/mock/mock_auth_gateway.dart';

void main() {
  group('AuthSession and validation', () {
    test('AuthSession toString masks tokens', () {
      final session = AuthSession(
        userId: 'demo-a',
        email: 'demo-a@pixelday.app',
        accessToken: 'super-secret-access-token',
        refreshToken: 'super-secret-refresh-token',
        expiresAt: DateTime(2026, 12, 22),
      );

      final text = session.toString();
      expect(text, isNot(contains('super-secret-access-token')));
      expect(text, isNot(contains('super-secret-refresh-token')));
      expect(text, contains('demo-a'));
    });

    test('invalid email and empty password do not call gateway (U01)', () async {
      final gateway = MockAuthGateway();
      final storage = InMemorySessionStorage();
      final controller = SessionController(
        authGateway: gateway,
        sessionStorage: storage,
      );

      await controller.signIn('', 'pixelday123');
      await controller.signIn('   ', 'pixelday123');
      await controller.signIn('bukan-email', 'pixelday123');
      await controller.signIn('demo-a@pixelday.app', '');

      expect(gateway.signInCallCount, 0);
      expect(controller.isAuthenticated, isFalse);
      expect(await storage.readSessionId(), isNull);
    });

    test('trims email but sends password verbatim (U01)', () async {
      final gateway = MockAuthGateway();
      final storage = InMemorySessionStorage();
      final controller = SessionController(
        authGateway: gateway,
        sessionStorage: storage,
      );

      await controller.signIn('  demo-a@pixelday.app  ', 'pixelday123');
      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUserId, 'demo-a');
      expect(controller.feedbackMessage, 'Berhasil masuk');
      expect(await storage.readSessionId(), 'demo-a');

      await controller.signOut();
      expect(await storage.readSessionId(), isNull);

      await controller.signIn('demo-a@pixelday.app', ' pixelday123 ');
      expect(controller.isAuthenticated, isFalse);
      expect(controller.feedbackMessage, 'Email atau sandi salah');
    });

    test('handles wrong credentials and network failure messages (U01)', () async {
      final gateway = MockAuthGateway();
      final storage = InMemorySessionStorage();
      final controller = SessionController(
        authGateway: gateway,
        sessionStorage: storage,
      );

      await controller.signIn('demo-a@pixelday.app', 'salah');
      expect(controller.isAuthenticated, isFalse);
      expect(controller.feedbackMessage, 'Email atau sandi salah');

      gateway.simulateNetworkFailure = true;
      await controller.signIn('demo-a@pixelday.app', 'pixelday123');
      expect(controller.isAuthenticated, isFalse);
      expect(controller.feedbackMessage, 'Server tidak dapat dihubungi');
    });
  });

  group('SessionController restore, logout, and stale isolation (U02)', () {
    test('coalesces concurrent restore calls and restores demo-a session', () async {
      final gate = Completer<void>();
      final gateway = MockAuthGateway(beforeResponse: () => gate.future);
      final storage = InMemorySessionStorage(initialSessionId: 'demo-a');
      final controller = SessionController(
        authGateway: gateway,
        sessionStorage: storage,
      );

      final first = controller.restore();
      final second = controller.restore();
      gate.complete();
      await Future.wait([first, second]);

      expect(gateway.restoreCallCount, 1);
      expect(controller.status, SessionStatus.authenticated);
      expect(controller.currentUserId, 'demo-a');
    });

    test('ignores stale sign-in response from previous account after switch', () async {
      final slowDemoA = Completer<void>();
      var calls = 0;
      final gateway = MockAuthGateway(
        beforeResponse: () {
          calls++;
          if (calls == 1) {
            return slowDemoA.future;
          }
          return Future<void>.value();
        },
      );
      final storage = InMemorySessionStorage();
      var clearCalls = 0;
      final controller = SessionController(
        authGateway: gateway,
        sessionStorage: storage,
        onClearSessionData: () => clearCalls++,
      );

      final staleSignIn = controller.signIn('demo-a@pixelday.app', 'pixelday123');
      await Future<void>.delayed(Duration.zero);

      await controller.signOut();
      await controller.signIn('demo-b@pixelday.app', 'pixelday123');
      expect(controller.currentUserId, 'demo-b');

      // Now let the stale demo-a response finish.
      slowDemoA.complete();
      await staleSignIn;

      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUserId, 'demo-b');
      expect(await storage.readSessionId(), 'demo-b');
      expect(clearCalls, greaterThanOrEqualTo(1));
    });
  });

  group('SessionGate and LoginPage widgets', () {
    testWidgets('locks submit button while sign-in is pending (U01)', (
      tester,
    ) async {
      final completer = Completer<void>();
      final gateway = MockAuthGateway(beforeResponse: () => completer.future);
      final storage = InMemorySessionStorage();
      final controller = SessionController(
        authGateway: gateway,
        sessionStorage: storage,
      );

      await tester.pumpWidget(
        MaterialApp(home: LoginPage(controller: controller)),
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'demo-a@pixelday.app',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'pixelday123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('login_submit_button')),
      );
      expect(button.onPressed, isNull);
      expect(gateway.signInCallCount, 1);

      completer.complete();
      await tester.pumpAndSettle();

      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUserId, 'demo-a');
    });

    testWidgets('toggles password visibility and fits 320x640 with 1.3x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final controller = SessionController(
        authGateway: MockAuthGateway(),
        sessionStorage: InMemorySessionStorage(),
      );

      await tester.pumpWidget(
        MaterialApp(home: LoginPage(controller: controller)),
      );
      await tester.pumpAndSettle();

      TextField field() => tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('login_password_field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field().obscureText, isTrue);

      await tester.ensureVisible(find.byTooltip('Tampilkan sandi'));
      await tester.tap(find.byTooltip('Tampilkan sandi'));
      await tester.pumpAndSettle();
      expect(field().obscureText, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows storage error recovery with Coba lagi and Masuk ulang', (
      tester,
    ) async {
      final storage = InMemorySessionStorage(failOnRead: true);
      final controller = SessionController(
        authGateway: MockAuthGateway(),
        sessionStorage: storage,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SessionGate(
            controller: controller,
            authenticatedBuilder: (_) => const Scaffold(body: Text('HOME')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text('Masuk ulang'), findsOneWidget);

      await tester.tap(find.text('Masuk ulang'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets(
      'cancel logout keeps session intact; confirm logout wipes stack (U02)',
      (tester) async {
        var confirmResult = false;
        var clearCalls = 0;
        final navigation = AppNavigation();
        final storage = InMemorySessionStorage(initialSessionId: 'demo-a');
        final period = PeriodController(
          nowProvider: () => DateTime(2026, 12, 21),
        );
        final session = SessionController(
          authGateway: MockAuthGateway(),
          sessionStorage: storage,
          onClearSessionData: () {
            clearCalls++;
            period.resetForLogout();
          },
        );

        await tester.pumpWidget(
          PixelDayMockApp(
            navigation: navigation,
            periodController: period,
            sessionController: session,
            confirmLogout: (_) async => confirmResult,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppShell), findsOneWidget);
        expect(session.currentUserId, 'demo-a');

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();

        // Cancelled: still authenticated on AppShell.
        expect(find.byType(AppShell), findsOneWidget);
        expect(session.isAuthenticated, isTrue);
        expect(clearCalls, 0);

        confirmResult = true;
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();

        // Confirmed: logged out on LoginPage, back stack cleared.
        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(AppShell), findsNothing);
        expect(session.isAuthenticated, isFalse);
        expect(await storage.readSessionId(), isNull);
        expect(clearCalls, 1);
        expect(navigation.navigatorKey.currentState!.canPop(), isFalse);
      },
    );

    testWidgets(
      'surfaces storageError on logout clear failure and recovers on retry (PR #4)',
      (tester) async {
        final storage = InMemorySessionStorage(
          initialSessionId: 'demo-a',
          failOnClear: true,
        );
        final navigation = AppNavigation();

        await tester.pumpWidget(
          PixelDayMockApp(
            navigation: navigation,
            sessionStorage: storage,
            confirmLogout: (_) async => true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppShell), findsOneWidget);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();

        expect(find.byType(AppShell), findsNothing);
        expect(find.text('Gagal menghapus sesi lokal'), findsOneWidget);
        expect(find.text('Coba lagi'), findsOneWidget);
        expect(find.text('Masuk ulang'), findsOneWidget);
        expect(navigation.navigatorKey.currentState!.canPop(), isFalse);

        storage.failOnClear = false;
        await tester.tap(find.text('Coba lagi'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(await storage.readSessionId(), isNull);
      },
    );
  });

  group('Logout storage cleanup failure (PR #4 review)', () {
    test('reopen stays logged out when clearSessionId fails', () async {
      final storage = InMemorySessionStorage(
        initialSessionId: 'demo-a',
        failOnClear: true,
      );
      final controller = SessionController(
        authGateway: MockAuthGateway(),
        sessionStorage: storage,
      );

      await controller.restore();
      expect(controller.isAuthenticated, isTrue);

      await controller.signOut();
      expect(controller.isAuthenticated, isFalse);
      expect(controller.status, SessionStatus.storageError);
      expect(controller.hasPendingLogoutCleanup, isTrue);
      expect(controller.feedbackMessage, isNotNull);

      final reopened = SessionController(
        authGateway: MockAuthGateway(),
        sessionStorage: storage,
      );
      await reopened.restore();

      expect(reopened.isAuthenticated, isFalse);
      expect(reopened.status, SessionStatus.unauthenticated);
    });

    test('double storage failure reports error until storage recovers', () async {
      final storage = InMemorySessionStorage(
        initialSessionId: 'demo-a',
        failOnClear: true,
        failOnWrite: true,
      );
      var clearCalls = 0;
      final controller = SessionController(
        authGateway: MockAuthGateway(),
        sessionStorage: storage,
        onClearSessionData: () => clearCalls++,
      );

      await controller.restore();
      expect(controller.isAuthenticated, isTrue);

      await controller.signOut();
      expect(controller.isAuthenticated, isFalse);
      expect(clearCalls, 1);
      expect(controller.status, SessionStatus.storageError);
      expect(controller.hasPendingLogoutCleanup, isTrue);

      storage.failOnClear = false;
      storage.failOnWrite = false;
      await controller.signOut();

      expect(controller.status, SessionStatus.unauthenticated);
      expect(controller.hasPendingLogoutCleanup, isFalse);
      expect(await storage.readSessionId(), isNull);
    });
  });
}
