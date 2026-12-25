import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/features/calendar/calendar_math.dart';
import 'package:pixelday/features/calendar/day_pixel.dart';

class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.year,
    required this.month,
    required this.today,
    required this.entryByDate,
    required this.onDayTap,
  });

  static const double _cellGap = 6.0;
  static const double _minGridWidth = 7 * 48 + 6 * _cellGap;

  final int year;
  final int month;
  final DateTime today;
  final JournalEntry? Function(String isoDate) entryByDate;
  final void Function(DateTime date, JournalEntry? entry) onDayTap;

  @override
  Widget build(BuildContext context) {
    final cells = buildMonthCells(year, month);
    final rowCount = cells.length ~/ 7;

    final gridContent = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var col = 0; col < weekdayLabels.length; col++) ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: PixelDaySpacing.sm),
                  child: Text(
                    weekdayLabels[col],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: PixelDayFonts.display,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PixelDayColors.textSecondary,
                    ),
                  ),
                ),
              ),
              if (col < 6) const SizedBox(width: _cellGap),
            ],
          ],
        ),
        for (var row = 0; row < rowCount; row++) ...[
          if (row > 0) const SizedBox(height: _cellGap),
          Row(
            children: [
              for (var col = 0; col < 7; col++) ...[
                Expanded(
                  child: _buildCell(cells[row * 7 + col]),
                ),
                if (col < 6) const SizedBox(width: _cellGap),
              ],
            ],
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _minGridWidth) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _minGridWidth,
              child: gridContent,
            ),
          );
        }
        return gridContent;
      },
    );
  }

  Widget _buildCell(DateTime? date) {
    if (date == null) {
      return const DayPixel(date: null, isToday: false, isFuture: false);
    }
    final iso = formatEntryDate(date);
    final entry = entryByDate(iso);
    final isToday = isSameCalendarDate(date, today);
    final isFuture = isFutureCalendarDate(date, today);
    return DayPixel(
      date: date,
      entry: entry,
      isToday: isToday,
      isFuture: isFuture,
      onTap: isFuture ? null : () => onDayTap(date, entry),
    );
  }
}
