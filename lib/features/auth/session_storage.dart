import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionStorageException implements Exception {
  const SessionStorageException(this.message);

  final String message;

  @override
  String toString() => 'SessionStorageException($message)';
}

abstract class SessionStorage {
  Future<void> save(AuthSession session) =>
      writeSessionId(session.refreshToken ?? session.userId);

  Future<String?> readSessionId();

  Future<void> writeSessionId(String sessionId);

  Future<void> clearSessionId();
}

class InMemorySessionStorage extends SessionStorage {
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

class SecureMockSessionStorage extends SessionStorage {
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

class SecureRestSessionStorage extends SessionStorage {
  SecureRestSessionStorage(String origin) : _key = 'pixelday_rest_v1:$origin';

  final String _key;
  static const _storage = FlutterSecureStorage();

  @override
  Future<void> save(AuthSession session) async {
    await _storage.write(
      key: _key,
      value: jsonEncode({
        'refresh_token': session.refreshToken!,
        'expires_at': session.expiresAt.toUtc().toIso8601String(),
      }),
    );
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key, true)) {
      throw const SessionStorageException('Gagal mengaktifkan pemulihan sesi.');
    }
  }

  @override
  Future<String?> readSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key) != true) return null;
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return null;
    // expires_at is for access only. An expired access token can still refresh.
    return switch (jsonDecode(raw)) {
      {'refresh_token': String value} when value.isNotEmpty => value,
      _ => throw const SessionStorageException('Sesi tersimpan rusak.'),
    };
  }

  @override
  Future<void> writeSessionId(String sessionId) {
    if (sessionId.isNotEmpty) {
      throw ArgumentError('Gunakan save untuk sesi REST.');
    }
    return _storage.write(key: _key, value: '');
  }

  @override
  Future<void> clearSessionId() async {
    // An independent opt-in prevents restore if the encrypted vault can't erase.
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.remove(_key)) {
        throw const SessionStorageException('Gagal memblokir pemulihan sesi.');
      }
    } finally {
      await _storage.delete(key: _key);
    }
  }
}
