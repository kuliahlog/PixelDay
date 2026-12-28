import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/session_controller.dart';

Dio restClient(String origin) {
  final uri = Uri.tryParse(origin);
  if (uri == null ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.path != '' && uri.path != '/') ||
      !(uri.isScheme('https') ||
          (kDebugMode &&
              uri.isScheme('http') &&
              (uri.host == '127.0.0.1' || uri.host == '10.0.2.2')))) {
    throw const FormatException('API_BASE_URL harus berupa origin HTTPS.');
  }
  const limit = Duration(seconds: 15);
  return Dio(
    BaseOptions(
      baseUrl: '${uri.origin}/api/v1',
      connectTimeout: limit,
      receiveTimeout: limit,
      sendTimeout: limit,
      contentType: Headers.jsonContentType,
      followRedirects: false,
    ),
  );
}

Options _bearer(String method, AuthSession session) => Options(
  method: method,
  headers: {'Authorization': 'Bearer ${session.accessToken}'},
);

final _id = RegExp(r'^[a-f0-9]{24}$');

class DioAuthGateway implements AuthGateway {
  DioAuthGateway(this._dio);
  final Dio _dio;

  @override
  Future<AuthResult> register({
    required String email,
    required String password,
  }) =>
      _authenticate('register', {'email': email.trim(), 'password': password});

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) => _authenticate('login', {'email': email.trim(), 'password': password});

  @override
  Future<AuthResult> restoreSession({required String sessionId}) =>
      _authenticate('refresh', {'refresh_token': sessionId});

  Future<AuthResult> _authenticate(
    String action,
    Map<String, String> input,
  ) async {
    try {
      final origin = Uri.parse(_dio.options.baseUrl);
      if (origin.host.endsWith('.onrender.com')) {
        // Render can take longer to wake up than the API request timeout.
        final health = await _dio.get<void>(
          origin.resolve('/health').toString(),
          options: Options(
            receiveTimeout: const Duration(seconds: 90),
            headers: {'Accept': 'application/json'},
            validateStatus: (_) => true,
          ),
        );
        if (health.statusCode != 204) {
          return AuthResult.networkUnavailable();
        }
      }
      final response = await _dio.post<Object?>('/auth/$action', data: input);
      if (response.data case {
        'user_id': String id,
        'email': String email,
        'access_token': String access,
        'refresh_token': String refresh,
        'expires_at': String expires,
      }) {
        final expiry = DateTime.tryParse(expires);
        if (response.statusCode == (action == 'register' ? 201 : 200) &&
            _id.hasMatch(id) &&
            SessionController.validateEmail(email) == null &&
            access.trim().isNotEmpty &&
            refresh.trim().isNotEmpty &&
            expiry != null &&
            expiry.isUtc) {
          return AuthResult.success(
            AuthSession(
              userId: id,
              email: email,
              accessToken: access,
              refreshToken: refresh,
              expiresAt: expiry,
            ),
          );
        }
      }
      return AuthResult.networkUnavailable(
        message: 'Respons sesi tidak valid.',
      );
    } on DioException catch (error) {
      if (action == 'register') {
        return switch (error.response?.statusCode) {
          409 => AuthResult.registrationRejected(),
          400 => AuthResult.registrationRejected(
            message: 'Periksa kembali alamat email dan sandi.',
          ),
          404 => AuthResult.registrationRejected(
            message: 'Pendaftaran belum tersedia di server.',
          ),
          _ => AuthResult.networkUnavailable(
            message: 'Pendaftaran belum terkonfirmasi. Coba masuk atau ulangi nanti.',
          ),
        };
      }
      if (error.response?.statusCode == 401) {
        return action == 'login'
            ? AuthResult.invalidCredentials()
            : AuthResult.sessionExpired();
      }
      return AuthResult.networkUnavailable();
    }
  }

  @override
  Future<void> signOut({AuthSession? session}) async {
    if (session != null) {
      await _dio.post<void>(
        '/auth/logout',
        data: {'refresh_token': session.refreshToken},
        options: _bearer('POST', session),
      );
    }
  }
}

class DioJournalGateway implements VersionedJournalGateway {
  DioJournalGateway(this._dio, this._controller)
    : _epoch = _controller.sessionEpoch,
      _userId = _controller.currentUserId!;

  final Dio _dio;
  final SessionController _controller;
  final int _epoch;
  final String _userId;

  AuthSession get _session {
    if (!_controller.isCurrentSession(_epoch, _userId)) {
      throw JournalRejection.unauthorized;
    }
    return _controller.session!;
  }

  Future<Object?> _request(
    String method, {
    int? year,
    String? id,
    JournalDraft? draft,
    DateTime? version,
  }) async {
    if (id != null && !_id.hasMatch(id)) throw JournalRejection.invalidInput;
    var session = _session;
    var refreshed = false;
    if (session.isExpiredAt(DateTime.now())) {
      if (!await _controller.renew(session)) {
        throw JournalRejection.unauthorized;
      }
      session = _session;
      refreshed = true;
    }
    while (true) {
      try {
        final options = _bearer(method, session);
        if (version != null) {
          options.headers!['If-Match'] =
              '"${version.toUtc().toIso8601String()}"';
        }
        final response = await _dio.request<Object?>(
          id == null ? '/journal-entries' : '/journal-entries/$id',
          data: draft?.toJson(),
          queryParameters: year == null ? null : {'year': year},
          options: options,
        );
        if (!_controller.isCurrentSession(_epoch, _userId)) {
          throw JournalRejection.unauthorized;
        }
        if (response.statusCode != (method == 'POST' ? 201 : 200)) {
          throw const FormatException('Status jurnal tidak valid.');
        }
        return response.data;
      } on DioException catch (error) {
        switch (error.response?.statusCode) {
          case 400:
            throw JournalRejection.invalidInput;
          case 404:
            throw JournalRejection.notFound;
          case 409:
            throw JournalRejection.dateConflict;
          case 412:
            throw JournalRejection.entryChanged;
          case 401:
            if (refreshed) throw JournalRejection.unauthorized;
            // Another request may already have rotated this access token.
            if (identical(_session, session) &&
                !await _controller.renew(session)) {
              throw JournalRejection.unauthorized;
            }
            if (method != 'GET') throw JournalRejection.unauthorized;
            session = _session;
            refreshed = true;
          default:
            // A lost write response must trigger GET verification in JournalStore.
            throw const FormatException('Hasil permintaan belum diketahui.');
        }
      }
    }
  }

  JournalEntry _entry(Object? data, {String? expectedId}) {
    if (data is Map<String, dynamic>) {
      final entry = JournalEntry.fromJson(data);
      if (_id.hasMatch(entry.id) &&
          (expectedId == null || entry.id == expectedId)) {
        return entry;
      }
    }
    throw const FormatException('Entri jurnal tidak valid.');
  }

  @override
  Future<List<JournalEntry>> listYear(int year) async {
    final data = await _request('GET', year: year);
    if (data is! List || data.length > 366) {
      throw const FormatException('Daftar tidak valid.');
    }
    final entries = <JournalEntry>[];
    final ids = <String>{};
    for (final item in data) {
      final entry = _entry(item);
      if (parseEntryDate(entry.entryDate).year != year ||
          !ids.add(entry.id) ||
          (entries.isNotEmpty &&
              entries.last.entryDate.compareTo(entry.entryDate) >= 0)) {
        throw const FormatException('Urutan atau tahun jurnal tidak valid.');
      }
      entries.add(entry);
    }
    return entries;
  }

  @override
  Future<JournalEntry> create(JournalDraft draft) async =>
      _entry(await _request('POST', draft: draft));

  @override
  Future<JournalEntry> update(
    String id,
    JournalDraft draft, {
    DateTime? version,
  }) async => _entry(
    await _request('PATCH', id: id, draft: draft, version: version),
    expectedId: id,
  );

  @override
  Future<String> remove(String id) async {
    final data = await _request('DELETE', id: id);
    if (data is Map && data['id'] == id) return id;
    throw const FormatException('Konfirmasi hapus tidak valid.');
  }
}
