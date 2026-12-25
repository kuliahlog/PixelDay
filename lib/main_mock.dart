import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/pixel_day.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_auth_gateway.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';

void main() => runApp(const PixelDayMockApp());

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
    this.journalDatabase,
    this.journalStore,
    this.journalGatewayBuilder,
    this.confirmLogout,
  });

  static DateTime defaultReferenceDate() => demoToday;

  final DateTime Function()? nowProvider;
  final bool startAuthenticated;
  final AppNavigation? navigation;
  final PeriodController? periodController;
  final AuthGateway? authGateway;
  final SessionStorage? sessionStorage;
  final SessionController? sessionController;
  final MockJournalDatabase? journalDatabase;
  final JournalStore? journalStore;
  final JournalGateway Function(String userId)? journalGatewayBuilder;
  final Future<bool> Function(BuildContext context)? confirmLogout;

  @override
  State<PixelDayMockApp> createState() => _PixelDayMockAppState();
}

class _PixelDayMockAppState extends State<PixelDayMockApp> {
  late final database =
      widget.journalDatabase ??
      MockJournalDatabase(
        today: () =>
            widget.periodController?.today ??
            widget.nowProvider?.call() ??
            demoToday,
      );

  @override
  Widget build(BuildContext context) => PixelDay(
    nowProvider: widget.nowProvider ?? PixelDayMockApp.defaultReferenceDate,
    navigation: widget.navigation,
    periodController: widget.periodController,
    authGateway: widget.authGateway ?? MockAuthGateway(),
    sessionStorage:
        widget.sessionStorage ??
        (widget.startAuthenticated
            ? InMemorySessionStorage(initialSessionId: demoA)
            : SecureMockSessionStorage()),
    sessionController: widget.sessionController,
    journalStore: widget.journalStore,
    journalGatewayBuilder: (session) =>
        (widget.journalGatewayBuilder ?? database.forAccount)(
          session.currentUserId!,
        ),
    confirmLogout: widget.confirmLogout,
  );
}
