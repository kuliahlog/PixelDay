import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';

/// Mengubah periode FE01. Callback opsional hanya dipanggil jika bulan berubah.
class MonthPicker extends StatelessWidget {
  const MonthPicker({super.key, required this.period, this.onChanged});

  final PeriodController period;
  final void Function(int year, int month)? onChanged;

  void _select(DateTime date) {
    if (!period.canSelectMonth(date.year, date.month)) return;
    final changed =
        period.activeYear != date.year || period.activeMonth != date.month;
    period.selectMonth(date.year, date.month);
    if (changed) onChanged?.call(date.year, date.month);
  }

  Future<void> _chooseMonth(BuildContext context) async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthDialog(period: period),
    );
    if (context.mounted && selected != null) _select(selected);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: period,
      builder: (context, _) {
        final year = period.activeYear;
        final month = period.activeMonth;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: year == 1 && month == 1
                      ? null
                      : () => _select(DateTime(year, month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _chooseMonth(context),
                    child: Text(
                      period.activeMonthLabel,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Bulan berikutnya',
                  onPressed: period.canGoNextMonth
                      ? () => _select(DateTime(year, month + 1))
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            TextButton(
              onPressed: () => _select(period.today),
              child: const Text('Hari ini'),
            ),
          ],
        );
      },
    );
  }
}

class _MonthDialog extends StatefulWidget {
  const _MonthDialog({required this.period});

  final PeriodController period;

  @override
  State<_MonthDialog> createState() => _MonthDialogState();
}

class _MonthDialogState extends State<_MonthDialog> {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  late int year = widget.period.activeYear;

  @override
  Widget build(BuildContext context) {
    final period = widget.period;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(PixelDaySpacing.lg),
      title: Row(
        children: [
          IconButton(
            tooltip: 'Tahun sebelumnya',
            onPressed: year > 1 ? () => setState(() => year--) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(child: Text('$year', textAlign: TextAlign.center)),
          IconButton(
            tooltip: 'Tahun berikutnya',
            onPressed: year < period.today.year
                ? () => setState(() => year++)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      content: SizedBox(
        width: 264,
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (var month = 1; month <= 12; month++)
              Semantics(
                selected:
                    year == period.activeYear && month == period.activeMonth,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(76, 48),
                    backgroundColor:
                        year == period.activeYear && month == period.activeMonth
                        ? PixelDayColors.emptyCell
                        : null,
                  ),
                  onPressed: period.canSelectMonth(year, month)
                      ? () => Navigator.pop(context, DateTime(year, month))
                      : null,
                  child: Text(_months[month - 1]),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
      ],
    );
  }
}
