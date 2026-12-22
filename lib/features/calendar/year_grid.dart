import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/features/calendar/calendar_math.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class YearGrid extends StatelessWidget {
  const YearGrid({
    super.key,
    required this.year,
    required this.today,
    required this.entryByDate,
    required this.onPreviousYear,
    required this.onNextYear,
    required this.onSelectMonth,
    this.isLoading = false,
  });

  static const double _monthLabelWidth = 52;
  static const double _pixelSize = 18;
  static const double _pixelGap = 4;

  final int year;
  final DateTime today;
  final JournalEntry? Function(String isoDate) entryByDate;
  final VoidCallback? onPreviousYear;
  final VoidCallback? onNextYear;
  final void Function(int year, int month) onSelectMonth;
  final bool isLoading;

  bool _isFutureMonth(int month) =>
      year > today.year || (year == today.year && month > today.month);

  @override
  Widget build(BuildContext context) {
    final canGoNext = year < today.year;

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
                  tooltip: 'Tahun sebelumnya',
                  onPressed: year > 1 ? onPreviousYear : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$year',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tahun berikutnya',
                  onPressed: canGoNext ? onNextYear : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: PixelDaySpacing.sm),
            const Divider(),
            const SizedBox(height: PixelDaySpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _monthLabelWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: _pixelSize + _pixelGap),
                      for (var month = 1; month <= 12; month++) ...[
                        _buildMonthLabel(context, month),
                        if (month < 12) const SizedBox(height: _pixelGap),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            for (var day = 1; day <= 31; day++) ...[
                              SizedBox(
                                width: _pixelSize,
                                height: _pixelSize,
                                child: Text(
                                  '$day',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: PixelDayColors.textSecondary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              if (day < 31) const SizedBox(width: _pixelGap),
                            ],
                          ],
                        ),
                        const SizedBox(height: _pixelGap),
                        for (var month = 1; month <= 12; month++) ...[
                          Row(
                            children: [
                              for (var day = 1; day <= 31; day++) ...[
                                _buildYearPixel(month, day),
                                if (day < 31) const SizedBox(width: _pixelGap),
                              ],
                            ],
                          ),
                          if (month < 12) const SizedBox(height: _pixelGap),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthLabel(BuildContext context, int month) {
    final disabled = _isFutureMonth(month);
    return Semantics(
      button: !disabled,
      enabled: !disabled,
      label: '${fullMonthLabels[month - 1]} $year',
      child: InkWell(
        key: Key('year_month_row_${year}_$month'),
        borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
        onTap: disabled ? null : () => onSelectMonth(year, month),
        child: SizedBox(
          width: _monthLabelWidth,
          height: _pixelSize,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              shortMonthLabels[month - 1],
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: disabled
                    ? PixelDayColors.textSecondary.withValues(alpha: 0.4)
                    : PixelDayColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildYearPixel(int month, int day) {
    if (!isValidCalendarDate(year, month, day)) {
      return const SizedBox(width: _pixelSize, height: _pixelSize);
    }
    final date = DateTime(year, month, day);
    final iso = formatEntryDate(date);
    final isFuture = isFutureCalendarDate(date, today);
    final isToday = isSameCalendarDate(date, today);
    final entry = isLoading ? null : entryByDate(iso);
    final mood = entry == null ? null : MoodStyle.fromCode(entry.mood);

    final Color color;
    final BoxBorder? border;
    if (mood != null) {
      color = mood.color;
      border = isToday
          ? Border.all(color: PixelDayColors.primary, width: 1.5)
          : Border.all(
              color: PixelDayColors.textPrimary.withValues(alpha: 0.06),
              width: 0.75,
            );
    } else if (isFuture) {
      color = PixelDayColors.background;
      border = Border.all(
        color: PixelDayColors.border.withValues(alpha: 0.7),
        width: 0.75,
      );
    } else {
      color = PixelDayColors.emptyCell;
      border = isToday
          ? Border.all(color: PixelDayColors.primary, width: 1.5)
          : null;
    }

    return Container(
      key: Key('year_pixel_$iso'),
      width: _pixelSize,
      height: _pixelSize,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: border,
      ),
    );
  }
}
