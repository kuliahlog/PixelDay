import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:provider/provider.dart';

enum AppTab { calendar, stats, profile }

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.openEditor,
    required this.openDetail,
    required this.openAbout,
    required this.onLogout,
    this.calendarBuilder,
    this.statsBuilder,
    this.profileBuilder,
    this.initialTab = AppTab.calendar,
    this.tabController,
  });

  final Future<void> Function(String date, {String? id}) openEditor;
  final Future<void> Function(String id) openDetail;
  final Future<void> Function() openAbout;
  final Future<void> Function() onLogout;
  final WidgetBuilder? calendarBuilder;
  final WidgetBuilder? statsBuilder;
  final WidgetBuilder? profileBuilder;
  final AppTab initialTab;
  final ValueNotifier<AppTab>? tabController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late AppTab _internalTab;

  AppTab get _currentTab => widget.tabController?.value ?? _internalTab;

  @override
  void initState() {
    super.initState();
    _internalTab = widget.initialTab;
    widget.tabController?.addListener(_handleTabControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabController != widget.tabController) {
      oldWidget.tabController?.removeListener(_handleTabControllerChanged);
      widget.tabController?.addListener(_handleTabControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.tabController?.removeListener(_handleTabControllerChanged);
    super.dispose();
  }

  void _handleTabControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _selectTab(int index) {
    final nextTab = AppTab.values[index];
    final controller = widget.tabController;
    if (controller != null) {
      controller.value = nextTab;
      return;
    }
    setState(() {
      _internalTab = nextTab;
    });
  }

  Widget _buildCurrentBody(BuildContext context) {
    switch (_currentTab) {
      case AppTab.calendar:
        return widget.calendarBuilder?.call(context) ??
            _CalendarPlaceholder(
              openEditor: widget.openEditor,
              openDetail: widget.openDetail,
            );
      case AppTab.stats:
        return widget.statsBuilder?.call(context) ?? const _StatsPlaceholder();
      case AppTab.profile:
        return widget.profileBuilder?.call(context) ??
            _ProfilePlaceholder(
              openAbout: widget.openAbout,
              onLogout: widget.onLogout,
            );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= PixelDayBreakpoints.tablet;
        final body = SafeArea(child: _buildCurrentBody(context));

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentTab.index,
                  onDestinationSelected: _selectTab,
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: PixelDaySpacing.md),
                    child: PixelCalendarLogo(size: 40),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      selectedIcon: Icon(Icons.calendar_month),
                      label: Text('Kalender'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.bar_chart_outlined),
                      selectedIcon: Icon(Icons.bar_chart),
                      label: Text('Statistik'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profil'),
                    ),
                  ],
                ),
                const VerticalDivider(
                  width: 2,
                  thickness: 2,
                  color: PixelDayColors.pixelBorder,
                ),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: PixelDayColors.pixelBorder,
                  width: 2,
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _currentTab.index,
              onDestinationSelected: _selectTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Kalender',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart),
                  label: 'Statistik',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthSwitcherCard extends StatelessWidget {
  const _MonthSwitcherCard({required this.period});

  final PeriodController period;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(PixelDaySpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: period.previousMonth,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    period.activeMonthLabel,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Bulan berikutnya',
                  onPressed: period.canGoNextMonth ? period.nextMonth : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: PixelDaySpacing.sm),
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: period.goToToday,
                child: const Text('Hari ini'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarPlaceholder extends StatelessWidget {
  const _CalendarPlaceholder({
    required this.openEditor,
    required this.openDetail,
  });

  final Future<void> Function(String date, {String? id}) openEditor;
  final Future<void> Function(String id) openDetail;

  @override
  Widget build(BuildContext context) {
    return Consumer<PeriodController>(
      builder: (context, period, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(PixelDaySpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PixelDayBreakpoints.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Bagaimana harimu?',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: PixelDaySpacing.md),
                  _MonthSwitcherCard(period: period),
                  const SizedBox(height: PixelDaySpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(PixelDaySpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kalender sementara FE01',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: PixelDaySpacing.sm),
                          const Text(
                            'Grid piksel akan dihubungkan pada FE03.',
                          ),
                          const SizedBox(height: PixelDaySpacing.lg),
                          Wrap(
                            spacing: PixelDaySpacing.sm,
                            runSpacing: PixelDaySpacing.sm,
                            children: [
                              FilledButton(
                                onPressed: () {
                                  openEditor(period.todayIso);
                                },
                                child: const Text('Catat hari ini'),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  openDetail('seed-2026-12-05');
                                },
                                child: const Text('Lihat contoh detail'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatsPlaceholder extends StatelessWidget {
  const _StatsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Consumer<PeriodController>(
      builder: (context, period, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(PixelDaySpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PixelDayBreakpoints.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Statistik',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: PixelDaySpacing.md),
                  _MonthSwitcherCard(period: period),
                  const SizedBox(height: PixelDaySpacing.md),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(PixelDaySpacing.lg),
                      child: Text(
                        'Grafik statistik bulanan akan dihubungkan pada FE07.',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder({
    required this.openAbout,
    required this.onLogout,
  });

  final Future<void> Function() openAbout;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(PixelDaySpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: PixelDayBreakpoints.maxFormWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Profil Tim',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: PixelDaySpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(PixelDaySpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Identitas anggota tim akan dihubungkan pada FE05.',
                      ),
                      const SizedBox(height: PixelDaySpacing.lg),
                      Wrap(
                        spacing: PixelDaySpacing.sm,
                        runSpacing: PixelDaySpacing.sm,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              openAbout();
                            },
                            child: const Text('Tentang PixelDay'),
                          ),
                          FilledButton(
                            onPressed: () {
                              onLogout();
                            },
                            child: const Text('Keluar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
