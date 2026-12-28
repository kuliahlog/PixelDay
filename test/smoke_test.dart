import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'a stale secure-storage backup cannot restore a logged-out account',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const vault = FlutterSecureStorage();
      final storage = SecureRestSessionStorage('https://test.invalid');
      await storage.save(
        AuthSession(
          userId: 'a',
          email: 'a@test.invalid',
          accessToken: 'access',
          refreshToken: 'refresh',
          expiresAt: DateTime.utc(2030),
        ),
      );
      final before = Map<String, String>.of(await vault.readAll());
      expect(before, isNotEmpty);
      await storage.clearSessionId();
      FlutterSecureStorage.setMockInitialValues(before);
      expect(
        await SecureRestSessionStorage('https://test.invalid').readSessionId(),
        isNull,
      );
    },
  );
  testWidgets('Debug without an override opens login against Render', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    const app = PixelDayApp();
    expect(app.origin, 'https://pixelday-be.onrender.com');
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('An invalid REST override fails closed', (tester) async {
    await tester.pumpWidget(
      const PixelDayApp(origin: 'https://pixelday-be.onrender.com/api/v1'),
    );
    expect(find.textContaining('API_BASE_URL'), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('REST ignores installed mock session', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'pixelday_mock_session_id': 'demo-a',
    });
    await tester.pumpWidget(
      const PixelDayApp(origin: 'https://api.example.invalid'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
