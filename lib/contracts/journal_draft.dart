import 'package:flutter/widgets.dart' show StringCharacters;

/// Urutan kontrak juga menjadi urutan legenda dan grafik.
enum MoodCode { happy, normal, sad, angry, tired }

/// Nilai kalender lokal, tanpa zona waktu atau konversi UTC.
DateTime parseEntryDate(String value) {
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    final date = DateTime.tryParse(value);
    // DateTime menormalisasi tanggal seperti 31 April menjadi 1 Mei.
    if (date != null && date.year > 0 && formatEntryDate(date) == value) {
      return date;
    }
  }
  throw const FormatException('Tanggal jurnal tidak sah.');
}

String formatEntryDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

final class JournalDraft {
  JournalDraft({
    required this.entryDate,
    required this.mood,
    required String title,
    required String body,
    required String activity,
    required this.energy,
  }) : title = title.trim(),
       body = body.trim(),
       activity = activity.trim() {
    parseEntryDate(entryDate);
    if (!MoodCode.values.asNameMap().containsKey(mood) ||
        energy < 1 ||
        energy > 5 ||
        this.title.isEmpty ||
        this.title.characters.length > 80 ||
        this.title.contains(RegExp(r'[\r\n]')) ||
        this.body.isEmpty ||
        this.body.characters.length > 2000 ||
        this.activity.isEmpty ||
        this.activity.characters.length > 100) {
      throw const FormatException('Field jurnal tidak sah.');
    }
  }

  final String entryDate;
  final String mood;
  final String title;
  final String body;
  final String activity;
  final int energy;

  factory JournalDraft.fromJson(Map<String, dynamic> json) => switch (json) {
    {
      'entry_date': String date,
      'mood': String mood,
      'title': String title,
      'body': String body,
      'activity': String activity,
      'energy': int energy,
    } =>
      JournalDraft(
        entryDate: date,
        mood: mood,
        title: title,
        body: body,
        activity: activity,
        energy: energy,
      ),
    _ => throw const FormatException('Format draf tidak sah.'),
  };

  Map<String, dynamic> toJson() => {
    'entry_date': entryDate,
    'mood': mood,
    'title': title,
    'body': body,
    'activity': activity,
    'energy': energy,
  };
}
