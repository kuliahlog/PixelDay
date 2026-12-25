import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';

/// Hanya penolakan definitif. Timeout/koneksi putus bukan bukti mutasi ditolak.
enum JournalRejection implements Exception {
  busy,
  verificationRequired,
  invalidInput,
  unauthorized,
  notFound,
  dateConflict,
  entryChanged,
}

/// A remote editor can reject a stale draft without overwriting a newer story.
abstract interface class VersionedJournalGateway implements JournalGateway {
  @override
  Future<JournalEntry> update(
    String id,
    JournalDraft draft, {
    DateTime? version,
  });
}

/// Gateway terikat pada sesi; pemilik tidak pernah dikirim dalam draf.
abstract interface class JournalGateway {
  Future<List<JournalEntry>> listYear(int year);
  Future<JournalEntry> create(JournalDraft draft);
  Future<JournalEntry> update(String id, JournalDraft draft);
  Future<String> remove(String id);
}
