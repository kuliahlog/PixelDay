import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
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

  static const double _monthLabelWidth = 44;
  static const double _pixelSize = 22;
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

    return PixelCard(
      padding: const EdgeInsets.all(PixelDaySpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _YearNavButton(
                tooltip: 'Tahun sebelumnya',
                icon: Icons.chevron_left,
                onPressed: year > 1 ? onPreviousYear : null,
              ),
              Expanded(
                child: Text(
                  '$year',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: PixelDayFonts.display,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: PixelDayColors.textPrimary,
                  ),
                ),
              ),
              _YearNavButton(
                tooltip: 'Tahun berikutnya',
                icon: Icons.chevron_right,
                onPressed: canGoNext ? onNextYear : null,
              ),
            ],
          ),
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
                              child: Center(
                                child: Text(
                                  '$day',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: PixelDayFonts.display,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: PixelDayColors.textSecondary,
                                  ),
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
          const SizedBox(height: PixelDaySpacing.md),
          Text(
            'Geser ke samping untuk melihat tanggal selanjutnya',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12,
            ),
          ),
        ],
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
                fontFamily: PixelDayFonts.display,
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
          ? Border.all(color: PixelDayColors.primary, width: 2)
          : Border.all(color: PixelDayColors.pixelBorder, width: 1);
    } else if (isFuture) {
      color = PixelDayColors.background;
      border = Border.all(
        color: PixelDayColors.border.withValues(alpha: 0.7),
      );
    } else {
      color = PixelDayColors.emptyCell;
      border = isToday
          ? Border.all(color: PixelDayColors.primary, width: 2)
          : null;
    }

    return Container(
      key: Key('year_pixel_$iso'),
      width: _pixelSize,
      height: _pixelSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(PixelDayRadius.yearPixel),
        border: border,
      ),
      child: mood == null
          ? null
          : Text(
              mood.marker,
              style: const TextStyle(
                fontFamily: PixelDayFonts.display,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: PixelDayColors.textPrimary,
                height: 1,
              ),
            ),
    );
  }
}

class _YearNavButton extends StatelessWidget {
  const _YearNavButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PixelDayColors.surface,
        borderRadius: BorderRadius.circular(PixelDayRadius.pixelControl),
        border: Border.all(
          color: enabled
              ? PixelDayColors.pixelBorder
              : PixelDayColors.border,
          width: 2,
        ),
        boxShadow: enabled
            ? const [
                BoxShadow(
                  color: PixelDayColors.pixelShadow,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: enabled
              ? PixelDayColors.textPrimary
              : PixelDayColors.textSecondary.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
