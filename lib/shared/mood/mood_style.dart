import 'package:material_ui/material_ui.dart';
import 'package:pixelday/contracts/journal_draft.dart';

/// Satu sumber warna, penanda, dan label untuk seluruh tampilan jurnal.
class MoodStyle {
  const MoodStyle._(this.code, this.emoji, this.label, this.marker, this.color);

  final String code;
  final String emoji;
  final String label;
  final String marker;
  final Color color;

  static final List<MoodStyle> values = List.unmodifiable(
    MoodCode.values.map((mood) {
      final (emoji, label, marker, color) = switch (mood) {
        MoodCode.happy => ('😄', 'Senang', 'S', const Color(0xFFA8E5C1)),
        MoodCode.normal => ('🙂', 'Biasa', 'N', const Color(0xFFFFE39B)),
        MoodCode.sad => ('😢', 'Sedih', 'D', const Color(0xFFACD4FF)),
        MoodCode.angry => ('😡', 'Marah', 'M', const Color(0xFFFFAFAE)),
        MoodCode.tired => ('😴', 'Lelah', 'L', const Color(0xFFCDBBFA)),
      };
      return MoodStyle._(mood.name, emoji, label, marker, color);
    }),
  );

  static MoodStyle fromCode(String code) =>
      values[MoodCode.values.byName(code).index];
}
