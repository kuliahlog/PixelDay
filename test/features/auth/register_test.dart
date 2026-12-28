import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/main_mock.dart';
import 'package:pixelday/mock/mock_auth_gateway.dart';

void main() {
  test('registration checks characters and bcrypt byte limit separately', () {
    final validate = SessionController.validateNewPassword;
    expect(validate(' ' * 8), isNotNull);
    expect(validate('😀' * 7), isNotNull);
    expect(validate('😀' * 8), isNull);
    expect(validate('😀' * 18), isNull);
    expect(validate('😀' * 19), isNotNull);
  });

  Future<void> openRegistration(WidgetTester tester) async {
    await tester.pumpAndSettle();
    final link = find.text('Belum punya akun? Daftar');
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('Buat akun'), findsOneWidget);
  }

  testWidgets('confirmation must match and two taps create one session', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    final gateway = MockAuthGateway(
      beforeResponse: () {
        calls++;
        return pending.future;
      },
    );
    final storage = InMemorySessionStorage();
    await tester.pumpWidget(
      PixelDayMockApp(authGateway: gateway, sessionStorage: storage),
    );
    await openRegistration(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new@example.org');
    await tester.enterText(fields.at(1), 'sandi uji');
    await tester.enterText(fields.at(2), 'beda');
    final submit = find.text('Daftar');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi sandi tidak cocok.'), findsOneWidget);
    expect(calls, 0);
    await tester.enterText(fields.at(2), 'sandi uji');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(calls, 1);
    pending.complete();
    await tester.pumpAndSettle();
    expect(await storage.readSessionId(), isNotNull);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('back from a duplicate email keeps only the email', (
    tester,
  ) async {
    final controller = SessionController(
      authGateway: MockAuthGateway(),
      sessionStorage: InMemorySessionStorage(),
    );
    await tester.pumpWidget(
      MaterialApp(home: LoginPage(controller: controller)),
    );
    await openRegistration(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'DEMO-A@pixelday.app');
    await tester.enterText(fields.at(1), 'sandi uji');
    await tester.enterText(fields.at(2), 'sandi uji');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Email sudah terdaftar'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('Email sudah terdaftar'), findsNothing);
    expect(find.text('DEMO-A@pixelday.app'), findsOneWidget);
    expect(fields, findsNWidgets(2));
    expect(tester.widget<TextFormField>(fields.last).controller!.text, isEmpty);
  });
}
