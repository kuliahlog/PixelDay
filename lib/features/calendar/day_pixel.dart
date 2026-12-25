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
        child: SizedBox(height: 50),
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
    final Color numberColor;
    final Color markerColor;
    final BoxBorder? border;

    if (mood != null) {
      backgroundColor = mood.color;
      marker = mood.marker;
      numberColor = PixelDayColors.textPrimary;
      markerColor = PixelDayColors.textPrimary;
      semanticLabel = '$dateLabel, ${mood.label}, buka jurnal';
      border = Border.all(
        color: isToday ? PixelDayColors.primary : PixelDayColors.pixelBorder,
        width: 2,
      );
    } else if (isFuture) {
      backgroundColor = PixelDayColors.background;
      marker = '·';
      numberColor = PixelDayColors.textSecondary.withValues(alpha: 0.55);
      markerColor = PixelDayColors.textSecondary.withValues(alpha: 0.45);
      semanticLabel = '$dateLabel, hari mendatang';
      border = Border.all(
        color: PixelDayColors.border.withValues(alpha: 0.7),
      );
    } else if (isToday) {
      backgroundColor = PixelDayColors.surface;
      marker = '–';
      numberColor = PixelDayColors.primary;
      markerColor = PixelDayColors.primary;
      semanticLabel = '$dateLabel, belum dicatat, tambah jurnal';
      border = Border.all(
        color: PixelDayColors.primary,
        width: 2,
      );
    } else {
      backgroundColor = PixelDayColors.emptyCell;
      marker = '–';
      numberColor = PixelDayColors.textSecondary;
      markerColor = PixelDayColors.textSecondary;
      semanticLabel = '$dateLabel, belum dicatat, tambah jurnal';
      border = null;
    }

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
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(
              horizontal: PixelDaySpacing.xs,
              vertical: 5,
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
                    fontFamily: PixelDayFonts.display,
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: numberColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  marker,
                  style: TextStyle(
                    fontFamily: PixelDayFonts.display,
                    fontSize: 15,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    color: markerColor,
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
