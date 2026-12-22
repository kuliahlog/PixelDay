import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';

abstract final class AppRouteNames {
  static const String login = '/login';
  static const String shell = '/app';
  static const String editor = '/editor';
  static const String detail = '/detail';
  static const String about = '/about';
}

class EditorRouteArgs {
  const EditorRouteArgs({required this.date, this.id});

  final String date;
  final String? id;
}

class DetailRouteArgs {
  const DetailRouteArgs({required this.id});

  final String id;
}

class AppNavigation {
  AppNavigation({GlobalKey<NavigatorState>? navigatorKey})
    : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>();

  final GlobalKey<NavigatorState> navigatorKey;

  NavigatorState? get _navigator => navigatorKey.currentState;

  Future<void> openEditor(String date, {String? id}) async {
    await _navigator?.pushNamed(
      AppRouteNames.editor,
      arguments: EditorRouteArgs(date: date, id: id),
    );
  }

  Future<void> openDetail(String id) async {
    await _navigator?.pushNamed(
      AppRouteNames.detail,
      arguments: DetailRouteArgs(id: id),
    );
  }

  Future<void> openAbout() async {
    await _navigator?.pushNamed(AppRouteNames.about);
  }

  Future<void> openShell() async {
    await _navigator?.pushNamedAndRemoveUntil(
      AppRouteNames.shell,
      (_) => false,
    );
  }

  Future<void> resetToLogin({VoidCallback? onClearData}) async {
    onClearData?.call();
    await _navigator?.pushNamedAndRemoveUntil(
      AppRouteNames.login,
      (_) => false,
    );
  }
}

class AppRoutes {
  const AppRoutes({
    required this.navigation,
    this.shellBuilder,
    this.loginBuilder,
    this.editorBuilder,
    this.detailBuilder,
    this.aboutBuilder,
    this.teamNames = const <String>[],
  });

  final AppNavigation navigation;
  final WidgetBuilder? shellBuilder;
  final WidgetBuilder? loginBuilder;
  final Widget Function(BuildContext context, EditorRouteArgs args)?
  editorBuilder;
  final Widget Function(BuildContext context, DetailRouteArgs args)?
  detailBuilder;
  final WidgetBuilder? aboutBuilder;
  final List<String> teamNames;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouteNames.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) =>
              loginBuilder?.call(context) ??
              _PlaceholderLoginPage(onSignedIn: navigation.openShell),
        );
      case AppRouteNames.editor:
        final args = settings.arguments;
        final editorArgs = args is EditorRouteArgs
            ? args
            : const EditorRouteArgs(date: '');
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) =>
              editorBuilder?.call(context, editorArgs) ??
              _PlaceholderEditorPage(args: editorArgs),
        );
      case AppRouteNames.detail:
        final args = settings.arguments;
        final detailArgs = args is DetailRouteArgs
            ? args
            : const DetailRouteArgs(id: '');
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) =>
              detailBuilder?.call(context, detailArgs) ??
              _PlaceholderDetailPage(args: detailArgs),
        );
      case AppRouteNames.about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) =>
              aboutBuilder?.call(context) ??
              _PlaceholderAboutPage(teamNames: teamNames),
        );
      case AppRouteNames.shell:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) =>
              shellBuilder?.call(context) ??
              const Scaffold(body: Center(child: Text('PixelDay'))),
        );
    }
  }
}

class _PlaceholderLoginPage extends StatelessWidget {
  const _PlaceholderLoginPage({required this.onSignedIn});

  final Future<void> Function() onSignedIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(PixelDaySpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PixelDayBreakpoints.maxFormWidth,
              ),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(PixelDaySpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'PixelDay',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: PixelDaySpacing.sm),
                      Text(
                        'Masuk sementara untuk pengujian navigasi FE01.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: PixelDaySpacing.xl),
                      FilledButton(
                        onPressed: () {
                          onSignedIn();
                        },
                        child: const Text('Masuk (Simulasi)'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderEditorPage extends StatelessWidget {
  const _PlaceholderEditorPage({required this.args});

  final EditorRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editor Jurnal')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PixelDaySpacing.lg),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(PixelDaySpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Halaman editor sementara',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: PixelDaySpacing.sm),
                  Text('Tanggal: ${args.date}'),
                  if (args.id != null) ...[
                    const SizedBox(height: PixelDaySpacing.xs),
                    Text('ID: ${args.id}'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderDetailPage extends StatelessWidget {
  const _PlaceholderDetailPage({required this.args});

  final DetailRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Jurnal')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PixelDaySpacing.lg),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(PixelDaySpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Halaman detail sementara',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: PixelDaySpacing.sm),
                  Text('ID: ${args.id}'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderAboutPage extends StatelessWidget {
  const _PlaceholderAboutPage({this.teamNames = const <String>[]});

  final List<String> teamNames;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PixelDaySpacing.lg),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(PixelDaySpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tentang PixelDay',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: PixelDaySpacing.sm),
                  const Text(
                    'Halaman sementara. Konten akhir akan diisi pada FE11.',
                  ),
                  if (teamNames.isNotEmpty) ...[
                    const SizedBox(height: PixelDaySpacing.sm),
                    Text('Tim pembuat: ${teamNames.join(', ')}'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
