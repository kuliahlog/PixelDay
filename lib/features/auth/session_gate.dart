import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/auth/login_page.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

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
    final moods = MoodStyle.values;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ExcludeSemantics(
              child: IgnorePointer(
                child: Stack(
                  children: [
                    _DecorPixel(top: 72, left: 32, color: moods[0].color),
                    _DecorPixel(top: 96, right: 42, color: moods[1].color),
                    _DecorPixel(top: 176, left: 60, color: moods[2].color),
                    _DecorPixel(top: 168, right: 72, color: moods[4].color),
                    _DecorPixel(bottom: 184, left: 42, color: moods[3].color),
                    _DecorPixel(bottom: 204, right: 56, color: moods[0].color),
                    _DecorPixel(bottom: 132, right: 36, color: moods[2].color),
                  ],
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(PixelDaySpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PixelCalendarLogo(size: 96),
                    const SizedBox(height: PixelDaySpacing.xl),
                    const Text(
                      'PixelDay',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: PixelDayFonts.display,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        color: PixelDayColors.textPrimary,
                        shadows: [
                          Shadow(
                            color: PixelDayColors.pixelShadow,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PixelDaySpacing.sm),
                    Text(
                      'Satu hari, satu warna, satu cerita.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 56),
                    const PixelLoadingBar(),
                    const SizedBox(height: PixelDaySpacing.md),
                    Text(
                      'Memeriksa sesi...',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorPixel extends StatelessWidget {
  const _DecorPixel({
    required this.color,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });

  final Color color;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(PixelDayRadius.yearPixel),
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
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(PixelDaySpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PixelDayBreakpoints.maxFormWidth,
              ),
              child: PixelCard(
                padding: const EdgeInsets.all(PixelDaySpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/illustrations/error_cloud.png',
                        width: 112,
                        height: 112,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (_, _, _) => Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: PixelDayColors.errorSoft,
                            borderRadius: BorderRadius.circular(
                              PixelDayRadius.pixelControl,
                            ),
                            border: Border.all(
                              color: PixelDayColors.error,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.cloud_off_rounded,
                            color: PixelDayColors.error,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: PixelDaySpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: PixelDaySpacing.sm),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: PixelDayColors.error,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: PixelDaySpacing.xl),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: PixelDaySpacing.sm,
                      runSpacing: PixelDaySpacing.sm,
                      children: [
                        PixelShadowBox(
                          child: FilledButton(
                            onPressed: () {
                              onRetry();
                            },
                            child: const Text('Coba lagi'),
                          ),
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
    );
  }
}
