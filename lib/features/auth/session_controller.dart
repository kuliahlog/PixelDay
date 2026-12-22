import 'package:flutter/foundation.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/session_storage.dart';

enum SessionStatus {
  checking,
  authenticated,
  unauthenticated,
  storageError,
  networkError,
}

class SessionController extends ChangeNotifier {
  SessionController({
    required this._authGateway,
    required this._sessionStorage,
    this.onClearSessionData,
  });

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  final AuthGateway _authGateway;
  final SessionStorage _sessionStorage;
  final VoidCallback? onClearSessionData;

  SessionStatus _status = SessionStatus.checking;
  AuthSession? _session;
  String? _feedbackMessage;
  bool _isBusy = false;
  bool _pendingLogoutCleanup = false;
  int _sessionEpoch = 0;
  Future<void>? _activeRestore;

  SessionStatus get status => _status;

  AuthSession? get session => _session;

  String? get currentUserId => _session?.userId;

  bool get isAuthenticated =>
      _status == SessionStatus.authenticated && _session != null;

  bool get isBusy => _isBusy;

  bool get hasPendingLogoutCleanup => _pendingLogoutCleanup;

  String? get feedbackMessage => _feedbackMessage;

  int get sessionEpoch => _sessionEpoch;

  bool isCurrentSession(int epoch, String userId) =>
      isAuthenticated && _sessionEpoch == epoch && _session?.userId == userId;

  static String? validateEmail(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Masukkan alamat email.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? validatePassword(String? raw) {
    if (raw == null || raw.isEmpty) {
      return 'Masukkan sandi.';
    }
    return null;
  }

  Future<void> restore() {
    if (_activeRestore != null) {
      return _activeRestore!;
    }
    final future = _runRestore();
    _activeRestore = future;
    future.whenComplete(() {
      if (identical(_activeRestore, future)) {
        _activeRestore = null;
      }
    });
    return future;
  }

  Future<void> _runRestore() async {
    final epoch = ++_sessionEpoch;
    _pendingLogoutCleanup = false;
    _status = SessionStatus.checking;
    _feedbackMessage = null;
    notifyListeners();

    String? savedSessionId;
    try {
      savedSessionId = await _sessionStorage.readSessionId();
    } catch (_) {
      if (epoch != _sessionEpoch) {
        return;
      }
      _session = null;
      _status = SessionStatus.storageError;
      _feedbackMessage = 'Gagal membaca sesi tersimpan.';
      notifyListeners();
      return;
    }

    if (epoch != _sessionEpoch) {
      return;
    }

    if (savedSessionId == null || savedSessionId.isEmpty) {
      _session = null;
      _status = SessionStatus.unauthenticated;
      notifyListeners();
      return;
    }

    final result = await _authGateway.restoreSession(sessionId: savedSessionId);
    if (epoch != _sessionEpoch) {
      return;
    }

    if (result.isSuccess) {
      _session = result.session;
      _status = SessionStatus.authenticated;
      _feedbackMessage = null;
      notifyListeners();
      return;
    }

    if (result.failureKind == AuthFailureKind.networkUnavailable) {
      _session = null;
      _status = SessionStatus.networkError;
      _feedbackMessage = result.message;
      notifyListeners();
      return;
    }

    await _clearStorageSilently();
    if (epoch != _sessionEpoch) {
      return;
    }
    _session = null;
    _status = SessionStatus.unauthenticated;
    _feedbackMessage = result.message;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    if (_isBusy) {
      return false;
    }

    final trimmedEmail = email.trim();
    final emailError = validateEmail(trimmedEmail);
    final passwordError = validatePassword(password);
    if (emailError != null || passwordError != null) {
      _feedbackMessage = emailError ?? passwordError;
      notifyListeners();
      return false;
    }

    final epoch = ++_sessionEpoch;
    _isBusy = true;
    _feedbackMessage = null;
    notifyListeners();

    try {
      // Send password verbatim without trimming or logging it.
      final result = await _authGateway.signIn(
        email: trimmedEmail,
        password: password,
      );

      if (epoch != _sessionEpoch) {
        return false;
      }

      if (!result.isSuccess) {
        _session = null;
        _status = SessionStatus.unauthenticated;
        _feedbackMessage = result.message;
        return false;
      }

      final nextSession = result.session!;
      try {
        await _sessionStorage.writeSessionId(nextSession.userId);
      } catch (_) {
        if (epoch != _sessionEpoch) {
          return false;
        }
        _session = null;
        _status = SessionStatus.storageError;
        _feedbackMessage = 'Gagal menyimpan sesi lokal.';
        return false;
      }

      if (epoch != _sessionEpoch) {
        return false;
      }

      if (_session != null && _session!.userId != nextSession.userId) {
        onClearSessionData?.call();
      }

      _session = nextSession;
      _pendingLogoutCleanup = false;
      _status = SessionStatus.authenticated;
      _feedbackMessage = result.message;
      return true;
    } finally {
      if (epoch == _sessionEpoch) {
        _isBusy = false;
        notifyListeners();
      }
    }
  }

  Future<void> signOut() async {
    final previousSession = _session;
    _sessionEpoch++;
    _isBusy = false;
    _session = null;
    _feedbackMessage = null;

    onClearSessionData?.call();
    final cleared = await _clearStorageStrictly();
    if (cleared) {
      _pendingLogoutCleanup = false;
      _status = SessionStatus.unauthenticated;
      _feedbackMessage = null;
    } else {
      await _scrubStorageFallback();
      _pendingLogoutCleanup = true;
      _status = SessionStatus.storageError;
      _feedbackMessage =
          'Gagal menghapus sesi lokal dari perangkat. Coba lagi atau masuk ulang.';
    }
    notifyListeners();

    try {
      await _authGateway.signOut(session: previousSession);
    } catch (_) {
      // Local logout must still complete even when remote revoke fails.
    }
  }

  Future<void> clearAndReauthenticate() async {
    _sessionEpoch++;
    _isBusy = false;
    _session = null;
    _feedbackMessage = null;
    onClearSessionData?.call();

    final cleared = await _clearStorageStrictly();
    final scrubbed = cleared ? true : await _scrubStorageFallback();
    if (scrubbed) {
      _pendingLogoutCleanup = false;
      _status = SessionStatus.unauthenticated;
      _feedbackMessage = null;
    } else {
      _pendingLogoutCleanup = true;
      _status = SessionStatus.storageError;
      _feedbackMessage =
          'Gagal menghapus sesi lokal dari perangkat. Coba lagi atau masuk ulang.';
    }
    notifyListeners();
  }

  Future<bool> _clearStorageStrictly() async {
    try {
      await _sessionStorage.clearSessionId();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _scrubStorageFallback() async {
    try {
      await _sessionStorage.writeSessionId('');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _clearStorageSilently() async {
    final cleared = await _clearStorageStrictly();
    if (!cleared) {
      await _scrubStorageFallback();
    }
  }
}
