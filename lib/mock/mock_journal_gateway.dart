import 'dart:async';

import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/mock/journal_seed.dart';

enum MockWriteFailure { timeoutBeforeCommit, timeoutAfterCommit }

/// Satu instance per proses demo. Logout mengganti gateway, bukan database.
class MockJournalDatabase {
  MockJournalDatabase({DateTime Function()? today})
    : _today = today ?? (() => demoToday);

  final DateTime Function() _today;
  final _accounts = {
    for (final account in journalSeed.entries)
      account.key: {for (final entry in account.value) entry.id: entry},
  };
  int _nextId = 1;

  MockJournalGateway forAccount(String userId) {
    if (userId.startsWith('mock-user-')) {
      _accounts.putIfAbsent(userId, () => <String, JournalEntry>{});
    }
    final entries = _accounts[userId];
    if (entries == null) throw JournalRejection.unauthorized;
    return MockJournalGateway._(this, entries);
  }
}

class MockJournalGateway implements JournalGateway {
  MockJournalGateway._(this._database, this._entries);

  final MockJournalDatabase _database;
  final Map<String, JournalEntry> _entries;
  Duration delay = Duration.zero;
  bool failNextRead = false;
  MockWriteFailure? nextWriteFailure;
  int readCount = 0;
  int writeCount = 0;

  @override
  Future<List<JournalEntry>> listYear(int year) async {
    readCount++;
    final fail = failNextRead;
    failNextRead = false;
    final prefix = '${year.toString().padLeft(4, '0')}-';
    final snapshot =
        _entries.values
            .where((entry) => entry.entryDate.startsWith(prefix))
            .toList()
          ..sort((a, b) => a.entryDate.compareTo(b.entryDate));
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw TimeoutException('GET');
    return snapshot;
  }

  Future<T> _write<T>(T Function() commit) async {
    writeCount++;
    final failure = nextWriteFailure;
    nextWriteFailure = null;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure == MockWriteFailure.timeoutBeforeCommit) {
      throw TimeoutException('Mutasi');
    }
    final result = commit();
    if (failure == MockWriteFailure.timeoutAfterCommit) {
      throw TimeoutException('Konfirmasi');
    }
    return result;
  }

  JournalEntry _save(JournalDraft draft, {String? id}) {
    final existing = _entries[id];
    if (id != null && existing == null) throw JournalRejection.notFound;
    if (draft.entryDate.compareTo(formatEntryDate(_database._today())) > 0) {
      throw JournalRejection.invalidInput;
    }
    if (_entries.values.any(
      (e) => e.entryDate == draft.entryDate && e.id != id,
    )) {
      throw JournalRejection.dateConflict;
    }
    final now = DateTime.now().toUtc();
    final entry = JournalEntry(
      id: id ?? 'mock-${_database._nextId++}',
      draft: draft,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    _entries[entry.id] = entry;
    return entry;
  }

  @override
  Future<JournalEntry> create(JournalDraft draft) => _write(() => _save(draft));

  @override
  Future<JournalEntry> update(String id, JournalDraft draft) =>
      _write(() => _save(draft, id: id));

  @override
  Future<String> remove(String id) => _write(() {
    if (_entries.remove(id) == null) throw JournalRejection.notFound;
    return id;
  });
}
