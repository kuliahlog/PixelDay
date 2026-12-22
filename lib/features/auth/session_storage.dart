import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStorageException implements Exception {
  const SessionStorageException(this.message);

  final String message;

  @override
  String toString() => 'SessionStorageException($message)';
}

abstract interface class SessionStorage {
  Future<String?> readSessionId();

  Future<void> writeSessionId(String sessionId);

  Future<void> clearSessionId();
}

class InMemorySessionStorage implements SessionStorage {
  InMemorySessionStorage({
    String? initialSessionId,
    this.failOnRead = false,
    this.failOnWrite = false,
    this.failOnClear = false,
  }) : _sessionId = initialSessionId;

  String? _sessionId;
  bool failOnRead;
  bool failOnWrite;
  bool failOnClear;

  @override
  Future<String?> readSessionId() async {
    if (failOnRead) {
      throw const SessionStorageException('Gagal membaca sesi lokal.');
    }
    return _sessionId;
  }

  @override
  Future<void> writeSessionId(String sessionId) async {
    if (failOnWrite) {
      throw const SessionStorageException('Gagal menyimpan sesi lokal.');
    }
    _sessionId = sessionId;
  }

  @override
  Future<void> clearSessionId() async {
    if (failOnClear) {
      throw const SessionStorageException('Gagal menghapus sesi lokal.');
    }
    _sessionId = null;
  }
}

class SecureMockSessionStorage implements SessionStorage {
  SecureMockSessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// Dedicated mock storage key, kept separate from Stage 2 REST session keys.
  static const String sessionKey = 'pixelday_mock_session_id';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readSessionId() async {
    try {
      return await _storage.read(key: sessionKey);
    } catch (_) {
      throw const SessionStorageException('Gagal membaca sesi lokal.');
    }
  }

  @override
  Future<void> writeSessionId(String sessionId) async {
    try {
      await _storage.write(key: sessionKey, value: sessionId);
    } catch (_) {
      throw const SessionStorageException('Gagal menyimpan sesi lokal.');
    }
  }

  @override
  Future<void> clearSessionId() async {
    try {
      await _storage.delete(key: sessionKey);
    } catch (_) {
      throw const SessionStorageException('Gagal menghapus sesi lokal.');
    }
  }
}
