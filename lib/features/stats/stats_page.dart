import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/features/stats/date_range_filter.dart';
import 'package:pixelday/features/stats/mood_bars.dart';
import 'package:pixelday/features/stats/summary.dart';
import 'package:pixelday/shared/dates/date_label.dart';
import 'package:pixelday/shared/dates/month_picker.dart';
import 'package:pixelday/shared/feedback/state_panel.dart';
import 'package:pixelday/shared/mood/mood_style.dart';
import 'package:provider/provider.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key, required this.openDetail, this.openEditor});

  final Future<void> Function(String id) openDetail;
  final Future<void> Function(String date, {String? id})? openEditor;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  // Jam perangkat dapat mundur saat aplikasi di latar belakang.
  bool _futurePeriod(PeriodController period) =>
      !period.canSelectMonth(period.activeYear, period.activeMonth) ||
      (period.hasCustomRange &&
          period.filterEndDate!.compareTo(period.todayIso) > 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Kalender tahunan boleh menjelajah tahun lain tanpa mengubah bulan aktif.
    final store = context.watch<JournalStore>();
    final period = context.watch<PeriodController>();
    if (ModalRoute.isCurrentOf(context) == false ||
        (store.year == period.activeYear && !_futurePeriod(period))) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          ModalRoute.isCurrentOf(context) == false ||
          store.isSaving) {
        return;
      }
      if (_futurePeriod(period)) period.goToToday();
      if (store.year != period.activeYear) store.loadYear(period.activeYear);
    });
  }

  @override
  Widget build(BuildContext context) {
    final period = context.watch<PeriodController>();
    final store = context.watch<JournalStore>();
    if (_futurePeriod(period)) return const SizedBox.shrink();
    final year = period.activeYear;
    final month = period.activeMonth;
    final first = DateTime(year, month);
    final end = DateTime(year, month + 1, 0);
    final last = end.isAfter(period.today) ? period.today : end;
    final matches = store.year == year;
    final failed = matches && store.loadState == JournalLoadState.failed;
    final ready = matches && store.loadState == JournalLoadState.ready;
    final summary =
        (ready || (matches && store.hasStaleData)) && !last.isBefore(first)
        ? summarize(
            store.entries,
            period.filterStartDate ?? formatEntryDate(first),
            period.filterEndDate ?? formatEntryDate(last),
            today: period.today,
          )
        : null;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 672),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 1 + (summary?.total ?? 0),
            itemBuilder: (_, index) {
              if (index > 0) {
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _entryRow(
                    context,
                    summary!.entries[index - 1],
                    ready,
                    period,
                    store,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    'Statistik',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  MonthPicker(
                    period: period,
                    onChanged: (y, _) => store.loadYear(y),
                  ),
                  if (!ready)
                    StatePanel(
                      message: failed
                          ? 'Gagal memuat jurnal $year.'
                          : 'Memuat jurnal $year…',
                      loading: !failed,
                      onAction: failed ? store.retry : null,
                    ),
                  if (summary != null) ...[
                    if (!ready) const Text('Menampilkan data terakhir.'),
                    DateRangeFilter(period: period, lastDay: last.day),
                    MoodBars(summary: summary),
                    if (summary.total == 0)
                      StatePanel(
                        message: period.hasCustomRange
                            ? 'Belum ada jurnal di rentang ini.'
                            : 'Belum ada cerita bulan ini. Pilih tanggal untuk mulai menulis.',
                        actionLabel: 'Tambah jurnal',
                        onAction:
                            !ready ||
                                widget.openEditor == null ||
                                period.hasCustomRange
                            ? null
                            : () => widget.openEditor!(formatEntryDate(last)),
                      )
                    else
                      Text(
                        'Cerita harian',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _entryRow(
    BuildContext context,
    JournalEntry entry,
    bool ready,
    PeriodController period,
    JournalStore store,
  ) {
    final mood = MoodStyle.fromCode(entry.mood);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Semantics(
          label: mood.label,
          child: Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: mood.color,
              borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
              border: Border.all(
                color: PixelDayColors.pixelBorder,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  entry.entryDate.substring(8, 10),
                  style: const TextStyle(
                    fontFamily: PixelDayFonts.display,
                    fontSize: 10,
                    height: 1.05,
                    fontWeight: FontWeight.w500,
                    color: PixelDayColors.textPrimary,
                  ),
                ),
                Text(
                  mood.marker,
                  style: const TextStyle(
                    fontFamily: PixelDayFonts.display,
                    fontSize: 14,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: PixelDayColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        title: Text(entry.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(dateLabel(entry.entryDate)),
        trailing: const Icon(Icons.chevron_right),
        onTap: !ready
            ? null
            : () async {
                final before = store.lastMutation;
                await widget.openDetail(entry.id);
                if (!context.mounted) return;
                final result = store.lastMutation;
                if (result != null &&
                    result != before &&
                    result.id == entry.id) {
                  final date = parseEntryDate(result.entryDate!);
                  period.selectMonth(date.year, date.month);
                }
              },
      ),
    );
  }
}
