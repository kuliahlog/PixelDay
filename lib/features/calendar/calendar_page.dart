import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/features/calendar/month_grid.dart';
import 'package:pixelday/features/calendar/year_grid.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/shared/dates/month_picker.dart';
import 'package:pixelday/shared/feedback/state_panel.dart';
import 'package:pixelday/shared/mood/mood_legend.dart';

enum CalendarViewMode { month, year }

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.period,
    required this.store,
    required this.openEditor,
    required this.openDetail,
  });

  final PeriodController period;
  final JournalStore store;
  final Future<void> Function(String date, {String? id}) openEditor;
  final Future<void> Function(String id) openDetail;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarViewMode _mode = CalendarViewMode.month;
  late int _yearViewYear;

  @override
  void initState() {
    super.initState();
    _yearViewYear = widget.period.activeYear;
  }

  void _ensureYearLoaded(int year) {
    if (widget.store.year != year) {
      widget.store.loadYear(year);
    }
  }

  void _handleModeChanged(CalendarViewMode mode) {
    setState(() {
      _mode = mode;
      if (mode == CalendarViewMode.year) {
        _yearViewYear = widget.period.activeYear;
      }
    });
    final targetYear = mode == CalendarViewMode.year
        ? _yearViewYear
        : widget.period.activeYear;
    _ensureYearLoaded(targetYear);
  }

  void _handleDayTap(DateTime date, JournalEntry? entry) {
    if (entry != null) {
      widget.openDetail(entry.id);
      return;
    }
    widget.openEditor(formatEntryDate(date));
  }

  Future<void> _openToday() async {
    final period = widget.period;
    final store = widget.store;
    final today = period.today;
    if (store.year != today.year) {
      period.goToToday();
      setState(() => _mode = CalendarViewMode.month);
      await store.loadYear(today.year);
    }
    if (!mounted ||
        store.year != today.year ||
        store.loadState != JournalLoadState.ready ||
        ModalRoute.isCurrentOf(context) == false) {
      return;
    }
    _handleDayTap(today, store.byDate(formatEntryDate(today)));
  }

  void _handleSelectMonthFromYear(int year, int month) {
    widget.period.selectMonth(year, month);
    setState(() {
      _mode = CalendarViewMode.month;
    });
    _ensureYearLoaded(year);
  }

  void _changeYearView(int nextYear) {
    if (nextYear < 1 || nextYear > widget.period.today.year) {
      return;
    }
    setState(() {
      _yearViewYear = nextYear;
    });
    widget.store.loadYear(nextYear);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.period, widget.store]),
      builder: (context, _) {
        final period = widget.period;
        final store = widget.store;
        final targetYear = _mode == CalendarViewMode.year
            ? _yearViewYear
            : period.activeYear;
        final isMatchingYear = store.year == targetYear;
        final isLoading =
            !isMatchingYear || store.loadState == JournalLoadState.loading;
        final isFailed =
            isMatchingYear && store.loadState == JournalLoadState.failed;
        final todayEntry =
            store.year == period.today.year &&
                store.loadState == JournalLoadState.ready
            ? store.byDate(period.todayIso)
            : null;
        final monthPrefix =
            '${period.activeYear.toString().padLeft(4, '0')}-'
            '${period.activeMonth.toString().padLeft(2, '0')}-';
        final hasEntriesInActiveMonth =
            isMatchingYear &&
            !isLoading &&
            !isFailed &&
            store.entries.any((e) => e.entryDate.startsWith(monthPrefix));

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= PixelDayBreakpoints.tablet;
            final mainContent = _buildMainContent(
              context: context,
              period: period,
              store: store,
              isMatchingYear: isMatchingYear,
              isLoading: isLoading,
              isFailed: isFailed,
              hasEntriesInActiveMonth: hasEntriesInActiveMonth,
            );

            final segment = PixelShadowBox(
              child: SegmentedButton<CalendarViewMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: CalendarViewMode.month,
                    label: Text('Bulan'),
                  ),
                  ButtonSegment(
                    value: CalendarViewMode.year,
                    label: Text('Tahun'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) =>
                    _handleModeChanged(selection.first),
              ),
            );

            final primaryAction = PixelShadowBox(
              child: FilledButton.icon(
                onPressed:
                    store.year == period.today.year &&
                        store.loadState != JournalLoadState.ready
                    ? null
                    : _openToday,
                icon: Icon(
                  todayEntry != null ? Icons.visibility_outlined : Icons.add,
                  size: 18,
                ),
                label: Text(
                  todayEntry != null ? 'Lihat hari ini' : 'Catat hari ini',
                ),
              ),
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(PixelDaySpacing.lg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Bagaimana harimu?',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: PixelDaySpacing.md),
                      if (isWide)
                        Wrap(
                          spacing: PixelDaySpacing.md,
                          runSpacing: PixelDaySpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [segment, primaryAction],
                        )
                      else ...[
                        SizedBox(width: double.infinity, child: segment),
                        if (_mode == CalendarViewMode.month) ...[
                          const SizedBox(height: PixelDaySpacing.md),
                          SizedBox(
                            width: double.infinity,
                            child: primaryAction,
                          ),
                        ],
                      ],
                      const SizedBox(height: PixelDaySpacing.lg),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: mainContent),
                            const SizedBox(width: PixelDaySpacing.lg),
                            const Expanded(child: _LegendCard()),
                          ],
                        )
                      else ...[
                        mainContent,
                        const SizedBox(height: PixelDaySpacing.md),
                        const _LegendCard(),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMainContent({
    required BuildContext context,
    required PeriodController period,
    required JournalStore store,
    required bool isMatchingYear,
    required bool isLoading,
    required bool isFailed,
    required bool hasEntriesInActiveMonth,
  }) {
    if (_mode == CalendarViewMode.year) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          YearGrid(
            year: _yearViewYear,
            today: period.today,
            isLoading: isLoading || isFailed,
            entryByDate: (iso) => isMatchingYear ? store.byDate(iso) : null,
            onPreviousYear: () => _changeYearView(_yearViewYear - 1),
            onNextYear: () => _changeYearView(_yearViewYear + 1),
            onSelectMonth: _handleSelectMonthFromYear,
          ),
          if (isFailed) ...[
            const SizedBox(height: PixelDaySpacing.md),
            StatePanel(
              message: 'Gagal memuat data jurnal.',
              actionLabel: 'Coba lagi',
              onAction: store.retry,
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelCard(
          padding: const EdgeInsets.all(PixelDaySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonthPicker(
                period: period,
                onChanged: (year, month) => _ensureYearLoaded(year),
              ),
              if (!isLoading && !isFailed) ...[
                const SizedBox(height: PixelDaySpacing.md),
                const Divider(),
                const SizedBox(height: PixelDaySpacing.md),
                MonthGrid(
                  year: period.activeYear,
                  month: period.activeMonth,
                  today: period.today,
                  entryByDate: store.byDate,
                  onDayTap: _handleDayTap,
                ),
              ],
            ],
          ),
        ),
        if (isLoading) ...[
          const SizedBox(height: PixelDaySpacing.md),
          const StatePanel(
            message: 'Memuat jurnal…',
            loading: true,
          ),
        ] else if (isFailed) ...[
          const SizedBox(height: PixelDaySpacing.md),
          StatePanel(
            message: 'Gagal memuat data jurnal.',
            actionLabel: 'Coba lagi',
            onAction: store.retry,
          ),
        ] else if (!hasEntriesInActiveMonth) ...[
          const SizedBox(height: PixelDaySpacing.md),
          PixelCard(
            backgroundColor: PixelDayColors.primarySoft,
            padding: const EdgeInsets.all(PixelDaySpacing.lg),
            child: Column(
              children: [
                Image.asset(
                  'assets/illustrations/empty_notebook.png',
                  width: 84,
                  height: 84,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: PixelDaySpacing.sm),
                const Text(
                  'Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: PixelDayColors.textPrimary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LegendCard extends StatelessWidget {
  const _LegendCard();

  @override
  Widget build(BuildContext context) {
    return PixelCard(
      padding: const EdgeInsets.all(PixelDaySpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Legenda mood',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: PixelDaySpacing.md),
          const MoodLegend(),
        ],
      ),
    );
  }
}
