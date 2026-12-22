import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';

const demoA = 'demo-a';
const demoB = 'demo-b';
final demoToday = DateTime(2026, 12, 21);

/// Fixture fiktif hanya untuk mock dan uji. Salin koleksinya saat mock dimulai.
final Map<String, List<JournalEntry>> journalSeed = Map.unmodifiable({
  demoA: List<JournalEntry>.unmodifiable([
    _entry(
      '2026-11-01',
      'happy',
      'Hari libur',
      'Bermain di taman.',
      'Bermain',
      4,
    ),
    _entry(
      '2026-11-02',
      'normal',
      'Kelas pagi',
      'Mencatat materi.',
      'Kuliah',
      3,
    ),
    _entry(
      '2026-11-03',
      'tired',
      'Selesai latihan',
      'Pulang lebih awal.',
      'Berlari',
      2,
    ),
    _entry(
      '2026-12-01',
      'happy',
      'Pagi cerah',
      'Menyusuri taman.',
      'Bersepeda',
      4,
    ),
    _entry(
      '2026-12-02',
      'normal',
      'Hari biasa',
      'Menamatkan satu bab.',
      'Membaca',
      3,
    ),
    _entry(
      '2026-12-03',
      'tired',
      'Hari panjang',
      'Istirahat lebih awal.',
      'Beres-beres',
      1,
    ),
    _entry(
      '2026-12-05',
      'happy',
      'Bertemu teman',
      'Sempat mengobrol.',
      'Jalan kaki',
      4,
    ),
    _entry('2026-12-06', 'sad', 'Hujan', 'Rindu rumah.', 'Menulis', 2),
  ]),
  demoB: const <JournalEntry>[],
});

JournalEntry _entry(
  String date,
  String mood,
  String title,
  String body,
  String activity,
  int energy,
) {
  final timestamp = DateTime.parse('${date}T12:00:00Z');
  return JournalEntry(
    id: 'seed-$date',
    draft: JournalDraft(
      entryDate: date,
      mood: mood,
      title: title,
      body: body,
      activity: activity,
      energy: energy,
    ),
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}
