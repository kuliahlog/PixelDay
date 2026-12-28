import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/api/rest.dart';
import 'package:pixelday/app/pixel_day.dart';
import 'package:pixelday/features/auth/session_storage.dart';

void main() => runApp(const PixelDayApp());

class PixelDayApp extends StatefulWidget {
  const PixelDayApp({
    super.key,
    this.origin = const String.fromEnvironment(
      'API_BASE_URL',
      // Android Emulator maps 10.0.2.2 to the development machine's loopback.
      defaultValue: kDebugMode ? 'http://10.0.2.2:8080' : '',
    ),
  });

  final String origin;

  @override
  State<PixelDayApp> createState() => _PixelDayAppState();
}

class _PixelDayAppState extends State<PixelDayApp> {
  Dio? _client;

  @override
  void initState() {
    super.initState();
    try {
      _client = restClient(widget.origin);
    } on FormatException {
      // A misconfigured build must not accept credentials.
    }
  }

  @override
  void dispose() {
    _client?.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final client = _client;
    if (client == null) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Konfigurasi PixelDay tidak valid. Periksa API_BASE_URL (HTTPS).',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return PixelDay(
      authGateway: DioAuthGateway(client),
      sessionStorage: SecureRestSessionStorage(client.options.baseUrl),
      journalGatewayBuilder: (session) => DioJournalGateway(client, session),
    );
  }
}
