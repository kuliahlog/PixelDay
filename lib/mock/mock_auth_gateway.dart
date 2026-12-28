import 'package:pixelday/features/auth/auth_gateway.dart';

class _MockAccount {
  const _MockAccount({
    required this.userId,
    required this.email,
    required this.password,
  });

  final String userId;
  final String email;
  final String password;
}

class MockAuthGateway implements AuthGateway {
  MockAuthGateway({
    this.simulateNetworkFailure = false,
    this.delay = Duration.zero,
    this.beforeResponse,
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now;

  final _accounts = <_MockAccount>[
    const _MockAccount(
      userId: 'demo-a',
      email: 'demo-a@pixelday.app',
      password: 'pixelday123',
    ),
    const _MockAccount(
      userId: 'demo-b',
      email: 'demo-b@pixelday.app',
      password: 'pixelday123',
    ),
  ];

  bool simulateNetworkFailure;
  Duration delay;
  Future<void> Function()? beforeResponse;
  final DateTime Function() _nowProvider;

  int signInCallCount = 0;
  int restoreCallCount = 0;
  int signOutCallCount = 0;

  Future<void> _waitIfNeeded() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (beforeResponse != null) {
      await beforeResponse!();
    }
  }

  AuthSession _buildSession(_MockAccount account) {
    final now = _nowProvider();
    return AuthSession(
      userId: account.userId,
      email: account.email,
      accessToken: 'mock-access-${account.userId}',
      expiresAt: now.add(const Duration(hours: 24)),
    );
  }

  @override
  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    await _waitIfNeeded();
    if (simulateNetworkFailure) return AuthResult.networkUnavailable();
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.any((account) => account.email == normalizedEmail)) {
      return AuthResult.registrationRejected();
    }
    final account = _MockAccount(
      userId: 'mock-user-${_accounts.length}',
      email: normalizedEmail,
      password: password,
    );
    _accounts.add(account);
    return AuthResult.success(_buildSession(account));
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    signInCallCount++;
    await _waitIfNeeded();

    if (simulateNetworkFailure) {
      return AuthResult.networkUnavailable();
    }

    final normalizedEmail = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.email.toLowerCase() == normalizedEmail &&
          account.password == password) {
        return AuthResult.success(_buildSession(account));
      }
    }
    return AuthResult.invalidCredentials();
  }

  @override
  Future<AuthResult> restoreSession({required String sessionId}) async {
    restoreCallCount++;
    await _waitIfNeeded();

    if (simulateNetworkFailure) {
      return AuthResult.networkUnavailable();
    }

    for (final account in _accounts) {
      if (account.userId == sessionId) {
        return AuthResult.success(_buildSession(account));
      }
    }
    return AuthResult.sessionExpired();
  }

  @override
  Future<void> signOut({AuthSession? session}) async {
    signOutCallCount++;
    await _waitIfNeeded();
  }
}
