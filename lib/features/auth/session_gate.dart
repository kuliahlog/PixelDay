import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({
    super.key,
    required this.controller,
    required this.authenticatedBuilder,
  });

  final SessionController controller;
  final WidgetBuilder authenticatedBuilder;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.status == SessionStatus.checking) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.controller.restore();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        switch (widget.controller.status) {
          case SessionStatus.checking:
            return const _SessionCheckingView();
          case SessionStatus.storageError:
          case SessionStatus.networkError:
            final isLogoutCleanupError =
                widget.controller.status == SessionStatus.storageError &&
                widget.controller.hasPendingLogoutCleanup;
            return _SessionErrorView(
              title: isLogoutCleanupError
                  ? 'Gagal menghapus sesi lokal'
                  : 'Gagal memeriksa sesi',
              message:
                  widget.controller.feedbackMessage ??
                  'Terjadi gangguan saat memeriksa sesi.',
              onRetry: isLogoutCleanupError
                  ? widget.controller.signOut
                  : widget.controller.restore,
              onReauthenticate: widget.controller.clearAndReauthenticate,
            );
          case SessionStatus.unauthenticated:
            return LoginPage(controller: widget.controller);
          case SessionStatus.authenticated:
            return widget.authenticatedBuilder(context);
        }
      },
    );
  }
}

class _SessionCheckingView extends StatelessWidget {
  const _SessionCheckingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(PixelDaySpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PixelDay',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: PixelDaySpacing.lg),
                const CircularProgressIndicator(),
                const SizedBox(height: PixelDaySpacing.md),
                const Text('Memeriksa sesi...'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionErrorView extends StatelessWidget {
  const _SessionErrorView({
    required this.title,
    required this.message,
    required this.onRetry,
    required this.onReauthenticate,
  });

  final String title;
  final String message;
  final Future<void> Function() onRetry;
  final Future<void> Function() onReauthenticate;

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
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: PixelDaySpacing.sm),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: PixelDayColors.error),
                      ),
                      const SizedBox(height: PixelDaySpacing.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: PixelDaySpacing.sm,
                        runSpacing: PixelDaySpacing.sm,
                        children: [
                          FilledButton(
                            onPressed: () {
                              onRetry();
                            },
                            child: const Text('Coba lagi'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              onReauthenticate();
                            },
                            child: const Text('Masuk ulang'),
                          ),
                        ],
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
