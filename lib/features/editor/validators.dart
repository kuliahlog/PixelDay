import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:pixelday/contracts/journal_draft.dart';

abstract final class Validators {
  static String? date(String? value, DateTime today) {
    try {
      if (!parseEntryDate(value ?? '').isAfter(today)) return null;
    } on FormatException {
      // Nilai rute tidak sah harus bisa dikoreksi lewat pemilih tanggal.
    }
    return 'Pilih tanggal hari ini atau sebelumnya.';
  }

  static String? mood(String? value) =>
      MoodCode.values.any((m) => m.name == value)
      ? null
      : 'Pilih suasana hatimu.';

  static String? energy(int? value) => value != null && value >= 1 && value <= 5
      ? null
      : 'Pilih tingkat energi 1–5.';

  static bool _valid(String? text, int limit) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isNotEmpty && trimmed.characters.length <= limit;
  }

  static String? title(String? text) =>
      _valid(text, 80) && !text!.trim().contains(RegExp(r'[\r\n]'))
      ? null
      : 'Isi judul sepanjang 1–80 karakter.';
  static String? body(String? text) =>
      _valid(text, 2000) ? null : 'Tulis cerita hingga 2.000 karakter.';
  static String? activity(String? text) =>
      _valid(text, 100) ? null : 'Tulis aktivitas hingga 100 karakter.';
}
