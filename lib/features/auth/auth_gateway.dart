class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.accessToken,
    required this.expiresAt,
    this.refreshToken,
  });

  final String userId;
  final String email;
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);

  @override
  String toString() => 'AuthSession(userId: $userId)';
}

enum AuthFailureKind {
  invalidCredentials,
  registrationRejected,
  networkUnavailable,
  sessionExpired,
  unknown,
}

class AuthResult {
  const AuthResult._({this.session, this.failureKind, required this.message});

  factory AuthResult.success(
    AuthSession session, {
    String message = 'Berhasil masuk',
  }) => AuthResult._(session: session, message: message);

  factory AuthResult.invalidCredentials({
    String message = 'Email atau sandi salah',
  }) => AuthResult._(
    failureKind: AuthFailureKind.invalidCredentials,
    message: message,
  );

  factory AuthResult.registrationRejected({
    String message = 'Email sudah terdaftar. Silakan masuk.',
  }) => AuthResult._(
    failureKind: AuthFailureKind.registrationRejected,
    message: message,
  );

  factory AuthResult.networkUnavailable({
    String message = 'Server tidak dapat dihubungi',
  }) => AuthResult._(
    failureKind: AuthFailureKind.networkUnavailable,
    message: message,
  );

  factory AuthResult.sessionExpired({
    String message = 'Sesi berakhir. Silakan masuk kembali.',
  }) => AuthResult._(
    failureKind: AuthFailureKind.sessionExpired,
    message: message,
  );

  final AuthSession? session;
  final AuthFailureKind? failureKind;
  final String message;

  bool get isSuccess => session != null && failureKind == null;
}

abstract interface class AuthGateway {
  Future<AuthResult> register({
    required String email,
    required String password,
  });

  Future<AuthResult> signIn({required String email, required String password});

  Future<AuthResult> restoreSession({required String sessionId});

  Future<void> signOut({AuthSession? session});
}
