import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_gate.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/mock/mock_auth_gateway.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const PixelDayMockApp());
}

Future<bool> _defaultConfirmLogout(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Keluar dari PixelDay?'),
      content: const Text(
        'Sesi aktif dan data sementara di layar akan dibersihkan.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
  return result ?? false;
}

class PixelDayMockApp extends StatefulWidget {
  const PixelDayMockApp({
    super.key,
    this.nowProvider,
    this.startAuthenticated = false,
    this.navigation,
    this.periodController,
    this.authGateway,
    this.sessionStorage,
    this.sessionController,
    this.confirmLogout,
  });

  static DateTime defaultReferenceDate() => DateTime(2026, 12, 21);

  final DateTime Function()? nowProvider;
  final bool startAuthenticated;
  final AppNavigation? navigation;
  final PeriodController? periodController;
  final AuthGateway? authGateway;
  final SessionStorage? sessionStorage;
  final SessionController? sessionController;
  final Future<bool> Function(BuildContext context)? confirmLogout;

  @override
  State<PixelDayMockApp> createState() => _PixelDayMockAppState();
}

class _PixelDayMockAppState extends State<PixelDayMockApp> {
  late final AppNavigation _navigation;
  late final PeriodController _periodController;
  late final bool _ownsPeriodController;
  late final SessionController _sessionController;
  late final bool _ownsSessionController;
  late final AppRoutes _routes;

  @override
  void initState() {
    super.initState();
    _navigation = widget.navigation ?? AppNavigation();
    if (widget.periodController != null) {
      _periodController = widget.periodController!;
      _ownsPeriodController = false;
    } else {
      _periodController = PeriodController(
        nowProvider:
            widget.nowProvider ?? PixelDayMockApp.defaultReferenceDate,
      );
      _ownsPeriodController = true;
    }

    if (widget.sessionController != null) {
      _sessionController = widget.sessionController!;
      _ownsSessionController = false;
    } else {
      final storage =
          widget.sessionStorage ??
          (widget.startAuthenticated
              ? InMemorySessionStorage(initialSessionId: 'demo-a')
              : SecureMockSessionStorage());
      _sessionController = SessionController(
        authGateway: widget.authGateway ?? MockAuthGateway(),
        sessionStorage: storage,
        onClearSessionData: _periodController.resetForLogout,
      );
      _ownsSessionController = true;
    }

    _routes = AppRoutes(
      navigation: _navigation,
      loginBuilder: (_) => LoginPage(
        controller: _sessionController,
        onAuthenticated: _navigation.openShell,
      ),
      shellBuilder: (_) => SessionGate(
        controller: _sessionController,
        authenticatedBuilder: (shellContext) => AppShell(
          openEditor: _navigation.openEditor,
          openDetail: _navigation.openDetail,
          openAbout: _navigation.openAbout,
          onLogout: () => _handleLogout(shellContext),
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirm = widget.confirmLogout ?? _defaultConfirmLogout;
    final approved = await confirm(context);
    if (!approved || !mounted) {
      return;
    }
    await _sessionController.signOut();
    await _navigation.resetToLogin();
  }

  @override
  void dispose() {
    if (_ownsSessionController) {
      _sessionController.dispose();
    }
    if (_ownsPeriodController) {
      _periodController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PeriodController>.value(
          value: _periodController,
        ),
        ChangeNotifierProvider<SessionController>.value(
          value: _sessionController,
        ),
      ],
      child: MaterialApp(
        title: 'PixelDay',
        debugShowCheckedModeBanner: false,
        theme: PixelDayTheme.light(),
        navigatorKey: _navigation.navigatorKey,
        initialRoute: AppRouteNames.shell,
        onGenerateRoute: _routes.onGenerateRoute,
      ),
    );
  }
}
