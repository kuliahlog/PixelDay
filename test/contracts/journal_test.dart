import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/mock/journal_seed.dart';

void main() {
  test('seed PRD: dua akun, delapan ID stabil dan seri November', () {
    final entries = journalSeed[demoA]!;
    expect(journalSeed[demoB], isEmpty);
    expect(entries.map((e) => e.id).toSet(), hasLength(8));
    expect(
      {for (final e in entries) e.entryDate: e.mood},
      {
        '2026-11-01': 'happy',
        '2026-11-02': 'normal',
        '2026-11-03': 'tired',
        '2026-12-01': 'happy',
        '2026-12-02': 'normal',
        '2026-12-03': 'tired',
        '2026-12-05': 'happy',
        '2026-12-06': 'sad',
      },
    );
    expect(() => entries.clear(), throwsUnsupportedError);
  });

  test('JSON draf hanya enam field; metadata entri tahan round trip', () {
    final entry = journalSeed[demoA]![3];
    expect(entry.draft.toJson(), {
      'entry_date': '2026-12-01',
      'mood': 'happy',
      'title': 'Pagi cerah',
      'body': 'Menyusuri taman.',
      'activity': 'Bersepeda',
      'energy': 4,
    });
    final copy = JournalEntry.fromJson(jsonDecode(jsonEncode(entry)));
    expect(copy.toJson(), entry.toJson());
    expect(copy.createdAt.isUtc, isTrue);
    expect(copy.updatedAt.isUtc, isTrue);
    expect(copy.id, entry.id);
  });

  test('tanggal lokal ketat, trim, batas karakter dan domain mood/energi', () {
    final json = journalSeed[demoA]!.first.draft.toJson();
    final draft = JournalDraft.fromJson({
      ...json,
      'entry_date': '2024-02-29',
      'title': '  ${'😄' * 80} ',
    });
    expect(draft.entryDate, '2024-02-29');
    expect(draft.title, '😄' * 80);
    for (final invalid in [
      {'entry_date': '2025-02-29'},
      {'entry_date': '2026-04-31'},
      {'entry_date': '2026-4-01'},
      {'entry_date': '2026-12-01T00:00:00Z'},
      {'mood': 'empty'},
      {'energy': 0},
      {'energy': 6},
      {'energy': 3.5},
      {'title': ' '},
      {'title': 'a\nb'},
      {'title': '😄' * 81},
      {'activity': 'a' * 101},
      {'body': 'a' * 2001},
    ]) {
      expect(
        () => JournalDraft.fromJson({...json, ...invalid}),
        throwsFormatException,
      );
    }
  });
}
