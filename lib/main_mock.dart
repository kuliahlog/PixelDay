import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/features/about/about_page.dart';
import 'package:pixelday/features/auth/auth_gateway.dart';
import 'package:pixelday/features/auth/session_controller.dart';
import 'package:pixelday/features/auth/session_gate.dart';
import 'package:pixelday/features/auth/session_storage.dart';
import 'package:pixelday/features/calendar/calendar_page.dart';
import 'package:pixelday/features/detail/journal_detail.dart';
import 'package:pixelday/features/editor/editor_page.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/profile/profile_page.dart';
import 'package:pixelday/features/profile/team_data.dart';
import 'package:pixelday/features/stats/stats_page.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_auth_gateway.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:pixelday/shared/dialogs/confirm_dialog.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const PixelDayMockApp());
}

Future<bool> _defaultConfirmLogout(BuildContext context) {
  return showConfirmDialog(
    context,
    title: 'Keluar dari PixelDay?',
    message: 'Sesi aktif dan data sementara di layar akan dibersihkan.',
    confirmLabel: 'Keluar',
    cancelLabel: 'Batal',
    destructive: true,
  );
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

class _PixelDayMockAppState extends State<PixelDayMockApp>
    with WidgetsBindingObserver {
  late final AppNavigation _navigation;
  late final PeriodController _periodController;
  late final bool _ownsPeriodController;
  late final MockJournalDatabase _journalDatabase;
  late final JournalStore _journalStore;
  late final bool _ownsJournalStore;
  late final SessionController _sessionController;
  late final bool _ownsSessionController;
  final ValueNotifier<AppTab> _tabController = ValueNotifier<AppTab>(
    AppTab.calendar,
  );
  late final AppRoutes _routes;
  String? _boundUserId;
  int _boundSessionEpoch = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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

    _journalDatabase =
        widget.journalDatabase ??
        MockJournalDatabase(today: () => _periodController.today);

    if (widget.journalStore != null) {
      _journalStore = widget.journalStore!;
      _ownsJournalStore = false;
    } else {
      _journalStore = JournalStore(_journalDatabase.forAccount(demoA))..clear();
      _ownsJournalStore = true;
    }

    if (widget.sessionController != null) {
      _sessionController = widget.sessionController!;
      _ownsSessionController = false;
    } else {
      final storage =
          widget.sessionStorage ??
          (widget.startAuthenticated
              ? InMemorySessionStorage(initialSessionId: demoA)
              : SecureMockSessionStorage());
      _sessionController = SessionController(
        authGateway: widget.authGateway ?? MockAuthGateway(),
        sessionStorage: storage,
        onClearSessionData: () {
          _journalStore.clear();
          _periodController.resetForLogout();
        },
      );
      _ownsSessionController = true;
    }

    _sessionController.addListener(_syncJournalWithSession);
    _syncJournalWithSession();

    _routes = AppRoutes(
      navigation: _navigation,
      teamNames: teamMemberNames,
      loginBuilder: _buildRootGate,
      shellBuilder: _buildRootGate,
      editorBuilder: (_, args) => EditorPage(
        date: args.date,
        id: args.id,
        onSaved: (_) => _returnToCalendarRoot(),
      ),
      detailBuilder: (_, args) => JournalDetail(
        entryId: args.id,
        store: _journalStore,
        onEdit: _navigation.openEditor,
        onDeleted: (deletedDate) {
          final parsed = parseEntryDate(deletedDate);
          _periodController.selectMonth(parsed.year, parsed.month);
          _returnToCalendarRoot();
        },
      ),
      aboutBuilder: (_) =>
          AboutPage(teamNames: teamMemberNames, version: '1.0.0+1'),
    );
  }

  void _returnToCalendarRoot() {
    _tabController.value = AppTab.calendar;
    _navigation.navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }

  void _syncJournalWithSession() {
    if (!_sessionController.isAuthenticated) {
      _boundUserId = null;
      _boundSessionEpoch = -1;
      _tabController.value = AppTab.calendar;
      return;
    }
    final userId = _sessionController.currentUserId;
    final epoch = _sessionController.sessionEpoch;
    if (userId == null ||
        (userId == _boundUserId && epoch == _boundSessionEpoch)) {
      return;
    }
    _boundUserId = userId;
    _boundSessionEpoch = epoch;
    try {
      final gatewayBuilder =
          widget.journalGatewayBuilder ?? _journalDatabase.forAccount;
      _journalStore.startSession(gatewayBuilder(userId));
      _journalStore.loadYear(_periodController.activeYear);
    } on JournalRejection {
      _journalStore.clear();
    }
  }

  Widget _buildRootGate(BuildContext _) => SessionGate(
    controller: _sessionController,
    authenticatedBuilder: (shellContext) => AppShell(
      tabController: _tabController,
      openEditor: _navigation.openEditor,
      openDetail: _navigation.openDetail,
      openAbout: _navigation.openAbout,
      onLogout: () => _handleLogout(shellContext),
      calendarBuilder: (_) => CalendarPage(
        period: _periodController,
        store: _journalStore,
        openEditor: _navigation.openEditor,
        openDetail: _navigation.openDetail,
      ),
      statsBuilder: (_) => StatsPage(
        openDetail: _navigation.openDetail,
        openEditor: _navigation.openEditor,
      ),
      profileBuilder: (profileContext) => ProfilePage(
        members: teamMembers,
        activeAccountEmail: _sessionController.session?.email,
        openAbout: _navigation.openAbout,
        onLogout: () => _handleLogout(profileContext),
      ),
    ),
  );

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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _periodController.refreshToday();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionController.removeListener(_syncJournalWithSession);
    _tabController.dispose();
    if (_ownsSessionController) {
      _sessionController.dispose();
    }
    if (_ownsJournalStore) {
      _journalStore.dispose();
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
        ChangeNotifierProvider<JournalStore>.value(
          value: _journalStore,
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
