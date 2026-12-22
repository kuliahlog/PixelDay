import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';

final class Summary {
  const Summary._(this.entries, this.counts, this.topCodes);

  final List<JournalEntry> entries;
  final Map<String, int> counts;
  final List<String> topCodes;
  int get total => entries.length;
  int percent(String code) =>
      total == 0 ? 0 : (100 * counts[code]! / total).round();
}

/// Tanggal ISO pada model sudah tervalidasi, sehingga urutan string sama
/// dengan urutan kalender. Filter hanya membuat salinan untuk tab Statistik.
Summary summarize(
  List<JournalEntry> entries,
  String start,
  String end, {
  DateTime? today,
}) {
  final first = parseEntryDate(start);
  final last = parseEntryDate(end);
  if (first.isAfter(last) ||
      first.year != last.year ||
      first.month != last.month ||
      (today != null && last.isAfter(today))) {
    throw ArgumentError('Rentang tanggal tidak sah.');
  }
  final counts = {for (final mood in MoodCode.values) mood.name: 0};
  final selected = <JournalEntry>[];
  var maximum = 0;
  for (final entry in entries) {
    if (entry.entryDate.compareTo(start) < 0 ||
        entry.entryDate.compareTo(end) > 0) {
      continue;
    }
    selected.add(entry);
    final count = counts[entry.mood]! + 1;
    counts[entry.mood] = count;
    if (count > maximum) maximum = count;
  }
  return Summary._(
    List.unmodifiable(selected),
    Map.unmodifiable(counts),
    List.unmodifiable(
      counts.keys.where((code) => maximum > 0 && counts[code] == maximum),
    ),
  );
}
