import 'package:pixelday/contracts/journal_draft.dart';

final class JournalEntry {
  JournalEntry({
    required this.id,
    required this.draft,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : createdAt = createdAt.toUtc(),
       updatedAt = updatedAt.toUtc() {
    if (id.trim().isEmpty) {
      throw const FormatException('ID jurnal kosong.');
    }
  }

  final String id;
  final JournalDraft draft;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get entryDate => draft.entryDate;
  String get mood => draft.mood;
  String get title => draft.title;
  String get body => draft.body;
  String get activity => draft.activity;
  int get energy => draft.energy;

  factory JournalEntry.fromJson(Map<String, dynamic> json) => switch (json) {
    {
      'id': String id,
      'created_at': String created,
      'updated_at': String updated,
    } =>
      JournalEntry(
        id: id,
        draft: JournalDraft.fromJson(json),
        createdAt: DateTime.parse(created),
        updatedAt: DateTime.parse(updated),
      ),
    _ => throw const FormatException('Metadata jurnal tidak sah.'),
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    ...draft.toJson(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
