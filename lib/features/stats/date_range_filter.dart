import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/contracts/journal_draft.dart';

class DateRangeFilter extends StatelessWidget {
  const DateRangeFilter({
    super.key,
    required this.period,
    required this.lastDay,
  });

  final PeriodController period;
  final int lastDay;

  Future<void> _choose(BuildContext context) async {
    final year = period.activeYear;
    final month = period.activeMonth;
    var start = period.hasCustomRange
        ? parseEntryDate(period.filterStartDate!).day
        : 1;
    var end = period.hasCustomRange
        ? parseEntryDate(period.filterEndDate!).day
        : lastDay;
    final items = [
      for (var day = 1; day <= lastDay; day++)
        DropdownMenuItem(value: day, child: Text('$day')),
    ];
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, rebuild) => AlertDialog(
          scrollable: true,
          title: Text(period.activeMonthLabel),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Mulai'),
                initialValue: start,
                items: items,
                onChanged: (value) => rebuild(() => start = value!),
              ),
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Sampai',
                  errorText: start > end
                      ? 'Tanggal akhir mendahului awal.'
                      : null,
                  errorMaxLines: 3,
                ),
                initialValue: end,
                items: items,
                onChanged: (value) => rebuild(() => end = value!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: start > end
                  ? null
                  : () {
                      if (context.mounted) {
                        period.setDateRange(
                          formatEntryDate(DateTime(year, month, start)),
                          formatEntryDate(DateTime(year, month, end)),
                        );
                      }
                      Navigator.pop(dialog);
                    },
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = period.hasCustomRange
        ? 'Tanggal ${parseEntryDate(period.filterStartDate!).day}–${parseEntryDate(period.filterEndDate!).day}'
        : 'Filter tanggal';
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.date_range_outlined),
          label: Text(label),
          onPressed: () => _choose(context),
        ),
        if (period.hasCustomRange)
          TextButton(onPressed: period.resetRange, child: const Text('Reset')),
      ],
    );
  }
}
