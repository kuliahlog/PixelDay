import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/features/calendar/calendar_math.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

class DayPixel extends StatelessWidget {
  const DayPixel({
    super.key,
    required this.date,
    required this.isToday,
    required this.isFuture,
    this.entry,
    this.onTap,
  });

  final DateTime? date;
  final bool isToday;
  final bool isFuture;
  final JournalEntry? entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final currentDate = date;
    if (currentDate == null) {
      return const ExcludeSemantics(
        child: SizedBox(height: 48),
      );
    }

    final iso = formatEntryDate(currentDate);
    final dateLabel = formatCalendarLabel(currentDate);
    final recordedEntry = entry;
    final mood = recordedEntry == null
        ? null
        : MoodStyle.fromCode(recordedEntry.mood);

    final Color backgroundColor;
    final String marker;
    final String semanticLabel;
    final Color foregroundColor;

    if (mood != null) {
      backgroundColor = mood.color;
      marker = mood.marker;
      foregroundColor = PixelDayColors.textPrimary;
      semanticLabel = '$dateLabel, ${mood.label}, buka jurnal';
    } else if (isFuture) {
      backgroundColor = PixelDayColors.background;
      marker = '·';
      foregroundColor = PixelDayColors.textPrimary.withValues(alpha: 0.45);
      semanticLabel = '$dateLabel, hari mendatang';
    } else {
      backgroundColor = PixelDayColors.emptyCell;
      marker = '–';
      foregroundColor = PixelDayColors.textPrimary;
      semanticLabel = '$dateLabel, belum dicatat, tambah jurnal';
    }

    final border = isToday
        ? Border.all(color: PixelDayColors.primary, width: 2)
        : Border.all(color: Colors.transparent, width: 1);

    final interactive = !isFuture && onTap != null;

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: interactive,
      enabled: !isFuture,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
        child: InkWell(
          key: Key('day_pixel_$iso'),
          borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
          onTap: interactive ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(
              horizontal: PixelDaySpacing.xs,
              vertical: PixelDaySpacing.xs,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
              border: border,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  currentDate.day.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: foregroundColor,
                  ),
                ),
                Text(
                  marker,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: foregroundColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

