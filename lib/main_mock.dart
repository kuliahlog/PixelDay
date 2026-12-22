import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/app/theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const PixelDayMockApp());
}

class PixelDayMockApp extends StatefulWidget {
  const PixelDayMockApp({
    super.key,
    this.nowProvider,
    this.startAuthenticated = true,
    this.navigation,
    this.periodController,
  });

  static DateTime defaultReferenceDate() => DateTime(2026, 12, 21);

  final DateTime Function()? nowProvider;
  final bool startAuthenticated;
  final AppNavigation? navigation;
  final PeriodController? periodController;

  @override
  State<PixelDayMockApp> createState() => _PixelDayMockAppState();
}

class _PixelDayMockAppState extends State<PixelDayMockApp> {
  late final AppNavigation _navigation;
  late final PeriodController _periodController;
  late final bool _ownsPeriodController;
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
    _routes = AppRoutes(
      navigation: _navigation,
      shellBuilder: (_) => AppShell(
        openEditor: _navigation.openEditor,
        openDetail: _navigation.openDetail,
        openAbout: _navigation.openAbout,
        onLogout: () => _navigation.resetToLogin(
          onClearData: _periodController.resetForLogout,
        ),
      ),
    );
  }

  @override
  void dispose() {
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
      ],
      child: MaterialApp(
        title: 'PixelDay',
        debugShowCheckedModeBanner: false,
        theme: PixelDayTheme.light(),
        navigatorKey: _navigation.navigatorKey,
        initialRoute: widget.startAuthenticated
            ? AppRouteNames.shell
            : AppRouteNames.login,
        onGenerateRoute: _routes.onGenerateRoute,
      ),
    );
  }
}
