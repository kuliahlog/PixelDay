// Peluncur uji mandiri: flutter run -t test/features/journal/demo_radit.dart
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/routes.dart';
import 'package:pixelday/app/shell.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/features/about/about_page.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (const bool.fromEnvironment('INTEGRATED')) {
    runApp(integratedDemo());
    return;
  }
  final gateway = MockJournalDatabase().forAccount(demoA);
  final store = JournalStore(gateway);
  final period = PeriodController(nowProvider: () => demoToday);
  if (const bool.fromEnvironment('BENCHMARK')) {
    await seedLeapYear(gateway);
    await store.loadYear(2024);
    period.selectMonth(2024, 12);
    runApp(demoApp(store, period, gateway));
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    // Ukur hingga akhir frame Flutter, di luar pemuatan data awal.
    final samples = <int>[];
    for (var month = 1; month <= 12; month++) {
      final timer = Stopwatch()..start();
      period.selectMonth(2024, month);
      await store.loadYear(2024);
      await WidgetsBinding.instance.endOfFrame;
      samples.add(timer.elapsedMicroseconds);
    }
    debugPrint(
      'N02: ${store.entries.length} hari, ${gateway.readCount} GET, µs: $samples',
    );
    return;
  }
  await store.loadYear(2026);
  runApp(demoApp(store, period, gateway));
}

// Simulasi integrasi FE01 untuk pengujian, tanpa menyentuh sesi perangkat.
Widget integratedDemo() {
  final database = MockJournalDatabase();
  final period = PeriodController(nowProvider: () => demoToday);
  final gateway = database.forAccount(demoA);
  final store = JournalStore(gateway)..clear();
  final session = SessionController(
    authGateway: MockAuthGateway(),
    sessionStorage: InMemorySessionStorage(initialSessionId: demoA),
    onClearSessionData: () {
      store.clear();
      period.resetForLogout();
    },
  );
  String? boundAccount;
  session.addListener(() {
    final account = session.currentUserId;
    if (account == boundAccount) return;
    boundAccount = account;
    if (account != null) {
      store.startSession(
        account == demoA ? gateway : database.forAccount(account),
      );
      store.loadYear(period.activeYear);
    }
  });
  return demoApp(store, period, gateway, session: session);
}

Future<void> seedLeapYear(MockJournalGateway gateway) async {
  for (var i = 0; i < 366; i++) {
    await gateway.create(
      JournalDraft(
        entryDate: formatEntryDate(DateTime(2024, 1, i + 1)),
        mood: MoodCode.values[i % MoodCode.values.length].name,
        title: 'Uji hari ${i + 1}',
        body: 'Uji N02',
        activity: 'Latihan',
        energy: 3,
      ),
    );
  }
}

Widget demoApp(
  JournalStore store,
  PeriodController period,
  MockJournalGateway gateway, {
  SessionController? session,
}) {
  final navigation = AppNavigation();
  Widget shell(BuildContext context) => SessionGate(
    controller: session!,
    authenticatedBuilder: (context) {
      Future<void> logout() async {
        final confirmed = await showConfirmDialog(
          context,
          title: 'Keluar dari PixelDay?',
          message: 'Sesi aktif dan data sementara di layar akan dibersihkan.',
          confirmLabel: 'Keluar',
          destructive: true,
        );
        if (confirmed) await session.signOut();
      }

      return AppShell(
        openEditor: navigation.openEditor,
        openDetail: navigation.openDetail,
        openAbout: navigation.openAbout,
        onLogout: logout,
        calendarBuilder: (_) => CalendarPage(
          period: period,
          store: store,
          openEditor: navigation.openEditor,
          openDetail: navigation.openDetail,
        ),
        statsBuilder: (_) => StatsPage(
          openDetail: navigation.openDetail,
          openEditor: navigation.openEditor,
        ),
        profileBuilder: (_) => ProfilePage(
          activeAccountEmail: session.session?.email,
          openAbout: navigation.openAbout,
          onLogout: logout,
        ),
      );
    },
  );
  final routes = AppRoutes(
    navigation: navigation,
    shellBuilder: session != null
        ? shell
        : (_) => Scaffold(
            appBar: AppBar(
              title: const Text('Uji Radit'),
              actions: [
                IconButton(
                  tooltip: 'Tambah 4 Desember',
                  icon: const Icon(Icons.add),
                  onPressed: () => navigation.openEditor('2026-12-04'),
                ),
                IconButton(
                  tooltip: 'Gagalkan GET sekali',
                  icon: const Icon(Icons.cloud_off_outlined),
                  onPressed: () => gateway.failNextRead = true,
                ),
                IconButton(
                  tooltip: 'Tentang',
                  onPressed: navigation.openAbout,
                  icon: const Icon(Icons.info_outline),
                ),
              ],
            ),
            body: StatsPage(
              openDetail: navigation.openDetail,
              openEditor: navigation.openEditor,
            ),
          ),
    editorBuilder: (context, args) => EditorPage(
      date: args.date,
      id: args.id,
      onSaved: (_) {
        if (session != null) {
          navigation.openShell();
        } else {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      },
    ),
    aboutBuilder: (_) =>
        AboutPage(teamNames: teamMemberNames, version: '1.2.0+3'),
    detailBuilder: (_, args) => JournalDetail(
      entryId: args.id,
      store: store,
      onEdit: navigation.openEditor,
      onDeleted: session == null
          ? null
          : (date) {
              final deleted = parseEntryDate(date);
              period.selectMonth(deleted.year, deleted.month);
              navigation.openShell();
            },
    ),
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: store),
      ChangeNotifierProvider.value(value: period),
      if (session != null) ChangeNotifierProvider.value(value: session),
    ],
    child: MaterialApp(
      theme: PixelDayTheme.light(),
      debugShowCheckedModeBanner: false,
      navigatorKey: navigation.navigatorKey,
      onGenerateRoute: routes.onGenerateRoute,
    ),
  );
}
