import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelday/api/rest.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/contracts/mutation_result.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/journal/journal_store.dart';

final draft = JournalDraft(
  entryDate: '2026-12-04',
  mood: 'angry',
  title: 'Uji',
  body: 'Fiktif',
  activity: 'Jalan',
  energy: 3,
);

void main() {
  test('debug permits the emulator host but rejects other HTTP origins', () {
    final local = restClient('http://10.0.2.2:8080');
    addTearDown(() => local.close(force: true));
    expect(local.options.baseUrl, 'http://10.0.2.2:8080/api/v1');
    for (final url in [
      '',
      'https://user:x@test.org',
      'http://external.org',
      'http://10.0.2.3:8080',
      'http://10.0.2.2:8080/api/v1',
      'https://test.org/api/v1',
      'https://test.org?key=x',
    ]) {
      expect(() => restClient(url), throwsFormatException);
    }
    final dio = restClient('https://test.org/');
    expect(dio.options.baseUrl, 'https://test.org/api/v1');
    expect(dio.options.followRedirects, isFalse);
  });
  test('Render checks readiness before sending login credentials', () async {
    final client = restClient('https://pixelday-be.onrender.com');
    addTearDown(() => client.close(force: true));
    final requests = <RequestOptions>[];
    var healthStatus = 204;
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          requests.add(request);
          if (request.uri.path == '/health') {
            handler.resolve(
              Response<void>(requestOptions: request, statusCode: healthStatus),
            );
            return;
          }
          handler.reject(
            DioException.badResponse(
              statusCode: 401,
              requestOptions: request,
              response: Response<void>(
                requestOptions: request,
                statusCode: 401,
              ),
            ),
          );
        },
      ),
    );
    final gateway = DioAuthGateway(client);
    Future<AuthResult> login() =>
        gateway.signIn(email: 'demo@example.org', password: 'uji-password');

    expect((await login()).failureKind, AuthFailureKind.invalidCredentials);
    expect(requests.map((req) => '${req.method} ${req.uri.path}'), [
      'GET /health',
      'POST /api/v1/auth/login',
    ]);
    expect(requests.first.data, isNull);
    expect(requests.first.receiveTimeout!.inSeconds, greaterThan(22));
    expect(requests.last.receiveTimeout, const Duration(seconds: 15));

    requests.clear();
    healthStatus = 200;
    expect((await login()).failureKind, AuthFailureKind.networkUnavailable);
    expect(requests.single.uri.path, '/health');
  });

  late Dio dio;
  late HttpServer server;
  late InMemorySessionStorage storage;
  late SessionController controller;
  late DioJournalGateway gateway;
  late int refreshes, writes, gets, status, refreshStatus;
  late Completer<void> refreshing;
  Completer<void>? hold;
  Completer<void>? holdWrite;
  SessionController newController() => SessionController(
    authGateway: DioAuthGateway(dio),
    sessionStorage: storage,
  );
  group('Dio over HTTP', () {
    setUp(() async {
      refreshes = writes = gets = 0;
      status = refreshStatus = 200;
      refreshing = Completer<void>();
      hold = null;
      holdWrite = null;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        final res = req.response;
        res.headers.contentType = ContentType.json;
        final body = await utf8.decoder.bind(req).join();
        switch (req.uri.path) {
          case '/api/v1/auth/register':
          case '/api/v1/auth/login':
          case '/api/v1/auth/refresh':
            if (req.uri.path.endsWith('refresh')) {
              expect(jsonDecode(body), {'refresh_token': 'refresh$refreshes'});
              refreshes++;
              if (!refreshing.isCompleted) refreshing.complete();
              await hold?.future;
              res.statusCode = refreshStatus;
            } else if (req.uri.path.endsWith('register')) {
              expect(req.method, 'POST');
              expect(jsonDecode(body), {
                'email': 'demo@example.org',
                'password': ' value  ',
              });
              res.statusCode = status;
              if (status == 409) {
                res.write('{"code":"email_taken"}');
                break;
              }
            } else {
              expect(jsonDecode(body), {
                'email': 'demo@example.org',
                'password': ' value ',
              });
            }
            res.write(
              jsonEncode({
                'user_id': '676000000000000000000001',
                'email': 'demo@example.org',
                'access_token': 'access$refreshes',
                'refresh_token': 'refresh$refreshes',
                'expires_at': '2099-01-01T00:00:00Z',
              }),
            );
          case '/api/v1/auth/logout':
            res.statusCode = 503;
          case '/api/v1/journal-entries':
            if (req.method == 'GET') {
              gets++;
              expect(req.uri.queryParameters, {'year': '2026'});
            } else {
              writes++;
              expect(jsonDecode(body), draft.toJson());
              await holdWrite?.future;
            }
            final bearer = req.headers.value('Authorization');
            expect(bearer, startsWith('Bearer access'));
            res.statusCode = bearer == 'Bearer access0' ? 401 : status;
            res.write(res.statusCode == 200 ? '[]' : '{}');
          default:
            fail('wrong route');
        }
        await res.close();
      });
      dio = restClient('http://127.0.0.1:${server.port}');
      storage = InMemorySessionStorage();
      controller = newController();
      expect(await controller.signIn(' demo@example.org ', ' value '), isTrue);
      gateway = DioJournalGateway(dio, controller);
    });
    tearDown(() async {
      dio.close(force: true);
      await server.close(force: true);
    });
    test(
      'register handles conflict, then persists the first session',
      () async {
        await controller.signOut();
        status = 409;
        expect(
          await controller.register('demo@example.org', ' value  '),
          isFalse,
        );
        expect(controller.feedbackMessage, contains('Email sudah terdaftar'));
        expect(await storage.readSessionId(), isNull);
        status = 201;
        expect(
          await controller.register(' demo@example.org ', ' value  '),
          isTrue,
        );
        expect(controller.session?.accessToken, 'access0');
        expect(await storage.readSessionId(), 'refresh0');
      },
    );

    test('concurrent 401: one refresh, same epoch, rotate on reopen', () async {
      final epoch = controller.sessionEpoch;
      expect(await storage.readSessionId(), 'refresh0');
      await Future.wait([gateway.listYear(2026), gateway.listYear(2026)]);
      expect(refreshes, 1);
      expect(gets, 4);
      expect(controller.sessionEpoch, epoch);
      final reopened = newController();
      await reopened.restore();
      expect(await storage.readSessionId(), 'refresh2');
      expect(reopened.session?.accessToken, 'access2');
    });
    test(
      'never replays a write, distinguishes rejection from unknown result',
      () async {
        final store = JournalStore(gateway);
        expect(
          (await store.create(draft)).reason,
          JournalRejection.unauthorized,
        );
        expect(refreshes, 1);
        expect(writes, 1);
        for (final item in {
          400: JournalRejection.invalidInput,
          404: JournalRejection.notFound,
          409: JournalRejection.dateConflict,
        }.entries) {
          status = item.key;
          expect((await store.create(draft)).reason, item.value);
        }
        status = 503;
        expect((await store.create(draft)).status, MutationStatus.unknown);
        status = 200;
        await store.retry();
        expect(store.needsVerification, isFalse);
        expect(writes, 5);
        status = 201;
        expect((await store.create(draft)).status, MutationStatus.unknown);
      },
    );
    test('receive timeout locks new writes until a successful GET', () async {
      final store = JournalStore(gateway);
      await store.loadYear(2026);
      holdWrite = Completer<void>();
      dio.options.receiveTimeout = const Duration(milliseconds: 150);
      final result = await store.create(draft);
      holdWrite!.complete();
      expect(result.status, MutationStatus.unknown);
      expect(
        (await store.create(draft)).reason,
        JournalRejection.verificationRequired,
      );
      await store.retry();
      expect(store.needsVerification, isFalse);
      expect(writes, 1);
    });
    test(
      'logout during refresh discards the late token and invalidates gateway',
      () async {
        hold = Completer<void>();
        final pending = expectLater(
          gateway.listYear(2026),
          throwsA(isA<Exception>()),
        );
        await refreshing.future;
        await controller.signOut();
        hold!.complete();
        await pending;
        expect(await storage.readSessionId(), isNull);
        expect(controller.isAuthenticated, isFalse);
        expect(gets, 1);
      },
    );
    test(
      'offline restore keeps credential; definitive rejection clears it',
      () async {
        final reopened = newController();
        refreshStatus = 503;
        await reopened.restore();
        expect(reopened.status, SessionStatus.networkError);
        expect(await storage.readSessionId(), 'refresh0');
        refreshes = 0;
        refreshStatus = 401;
        await reopened.restore();
        expect(reopened.status, SessionStatus.unauthenticated);
        expect(await storage.readSessionId(), isNull);
      },
    );
    test('rejected refresh clears active data', () async {
      refreshStatus = 401;
      await expectLater(gateway.listYear(2026), throwsA(isA<Exception>()));
      expect(controller.isAuthenticated, isFalse);
      expect(await storage.readSessionId(), isNull);
    });
  });
}
