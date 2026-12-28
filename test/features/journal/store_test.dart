import 'package:flutter_test/flutter_test.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/contracts/mutation_result.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';

JournalDraft draft(String date, [String mood = 'angry']) => JournalDraft(
  entryDate: date,
  mood: mood,
  title: 'Hari latihan',
  body: 'Mencoba kembali.',
  activity: 'Latihan',
  energy: 3,
);

void main() {
  late MockJournalDatabase database;
  late MockJournalGateway gateway;
  late JournalStore store;

  setUp(() {
    database = MockJournalDatabase();
    gateway = database.forAccount(demoA);
    store = JournalStore(gateway);
  });

  tearDown(() => store.dispose());

  test('server conflict reloads the newly occupied day', () async {
    await store.loadYear(2026);
    final date = '2026-12-04';
    final entry = await database.forAccount(demoA).create(draft(date));
    expect(
      (await store.create(draft(date))).reason,
      JournalRejection.dateConflict,
    );
    expect(store.byDate(date)?.id, entry.id);
  });

  test(
    'returning to source year verifies uncertain move before new writes',
    () async {
      await store.loadYear(2026);
      final id = store.byDate('2026-12-05')!.id;
      gateway.nextWriteFailure = MockWriteFailure.timeoutAfterCommit;
      await store.update(id, draft('2025-01-01'));
      gateway.failNextRead = true;
      await store.loadYear(2026);
      expect(store.year, 2026);
      expect(store.loadState, JournalLoadState.failed);
      expect(store.needsVerification, isTrue);
      await store.retry();
      expect(store.year, 2026);
      expect(store.needsVerification, isFalse);
      expect(store.byId(id), isNull);
      expect(gateway.writeCount, 1);
    },
  );

  test('GET lama tidak mengembalikan data sebelum mutasi', () async {
    gateway.delay = const Duration(milliseconds: 10);
    final pending = store.loadYear(2026);
    gateway.delay = Duration.zero;
    final result = await store.create(draft('2026-12-04'));
    await pending;
    expect(result.status, MutationStatus.synced);
    expect(store.byDate('2026-12-04')!.id, result.id);
    expect(store.entries, hasLength(9));
  });

  test('ID dihapus sesi lain: tolak edit lalu perbarui daftar', () async {
    await store.loadYear(2026);
    final id = store.byDate('2026-12-01')!.id;
    await database.forAccount(demoA).remove(id);
    final result = await store.update(id, draft('2026-12-04'));
    expect(result.reason, JournalRejection.notFound);
    expect(store.byId(id), isNull);
    expect(store.byDate('2026-12-04'), isNull);
    expect(store.entries, hasLength(7));
  });

  test(
    'GET satu kali per tahun; tambah, ubah, hapus sesuai Progres 2',
    () async {
      await store.loadYear(2026);
      await store.loadYear(2026);
      expect(gateway.readCount, 1);
      expect(store.entries, hasLength(8));
      expect(() => store.entries.clear(), throwsUnsupportedError);
      const date = '2026-12-04';
      final created = await store.create(draft(date));
      expect(created.status, MutationStatus.synced);
      final id = store.byDate(date)!.id;
      expect(store.byId(id)!.mood, 'angry');
      final edited = await store.update(id, draft(date, 'happy'));
      expect(edited.id, id);
      final december = store.entries.where(
        (e) => e.entryDate.startsWith('2026-12'),
      );
      expect(december, hasLength(6));
      expect(december.where((e) => e.mood == 'happy'), hasLength(3));
      expect((await store.remove(id)).status, MutationStatus.synced);
      expect(store.byDate(date), isNull);
      expect(store.entries, orderedEquals(journalSeed[demoA]!));
      expect(gateway.readCount, 4);
    },
  );

  test('bentrok tidak menimpa entri; tanggal mendatang ditolak', () async {
    await store.loadYear(2026);
    final original = store.byDate('2026-12-05')!;
    final conflict = draft('2026-12-01');
    for (final result in [
      await store.create(conflict),
      await store.update(original.id, conflict),
    ]) {
      expect(result.status, MutationStatus.rejected);
      expect(result.reason, JournalRejection.dateConflict);
    }
    expect(
      (await store.create(draft('2026-12-22'))).reason,
      JournalRejection.invalidInput,
    );
    expect(await gateway.listYear(2026), orderedEquals(journalSeed[demoA]!));
  });

  test('pindah lintas tahun menjaga ID dan membatalkan cache asal', () async {
    await store.loadYear(2024);
    await store.loadYear(2026);
    final original = store.byDate('2026-12-05')!;
    await store.update(original.id, draft('2024-02-29'));
    expect(store.year, 2024);
    expect(store.byDate('2024-02-29')!.id, original.id);
    expect(store.entries, hasLength(1));
    await store.loadYear(2026);
    expect(store.byId(original.id), isNull);
    expect(store.entries, hasLength(7));
    expect(gateway.readCount, 4);
  });

  test('GET gagal berbeda dari tahun kosong, retry hanya membaca', () async {
    await store.loadYear(2026);
    gateway.failNextRead = true;
    await store.loadYear(2025);
    expect(store.loadState, JournalLoadState.failed);
    expect(store.entries, isEmpty);
    await store.retry();
    expect(store.loadState, JournalLoadState.ready);
    expect(store.entries, isEmpty);
    expect(gateway.writeCount, 0);
  });

  test(
    'POST dan DELETE terkonfirmasi tetap berlaku saat refresh gagal',
    () async {
      await store.loadYear(2026);
      gateway.failNextRead = true;
      final result = await store.create(draft('2026-12-04'));
      expect(result.status, MutationStatus.savedNeedsRefresh);
      expect(store.hasStaleData, isTrue);
      expect(store.byDate('2026-12-04')!.id, result.id);
      await store.retry();
      expect(store.hasStaleData, isFalse);
      expect(store.entries, hasLength(9));
      expect(gateway.writeCount, 1);
      gateway.failNextRead = true;
      final removed = await store.remove(result.id!);
      expect(removed.status, MutationStatus.savedNeedsRefresh);
      expect(store.byId(result.id!), isNull);
      await store.retry();
      expect(gateway.writeCount, 2);
      expect(store.entries, hasLength(8));
    },
  );

  for (final failure in MockWriteFailure.values) {
    test(
      'timeout $failure: periksa GET sebelum mengizinkan kirim ulang',
      () async {
        await store.loadYear(2026);
        gateway.nextWriteFailure = failure;
        final data = draft('2026-12-04');
        expect((await store.create(data)).status, MutationStatus.unknown);
        expect(store.needsVerification, isTrue);
        await store.create(data);
        expect(gateway.writeCount, 1);
        gateway.failNextRead = true;
        await store.retry();
        expect(store.needsVerification, isTrue);
        await store.retry();
        expect(store.needsVerification, isFalse);
        expect(
          store.byDate(data.entryDate) != null,
          failure == MockWriteFailure.timeoutAfterCommit,
        );
        expect(gateway.writeCount, 1);
      },
    );
  }

  test(
    'dua ketukan, lalu logout saat simpan: satu mutasi dan akun terpisah',
    () async {
      await store.loadYear(2026);
      gateway.delay = const Duration(milliseconds: 10);
      final data = draft('2026-12-04');
      final pending = store.create(data);
      expect((await store.create(data)).status, MutationStatus.rejected);
      store.clear();
      expect(store.entries, isEmpty);
      store.startSession(database.forAccount(demoB));
      await store.loadYear(2026);
      await pending;
      expect(store.entries, isEmpty);
      expect(gateway.writeCount, 1);
      await store.create(data);
      expect(store.entries, hasLength(1));
      final bId = store.entries.single.id;
      final a = database.forAccount(demoA);
      await expectLater(a.remove(bId), throwsA(JournalRejection.notFound));
      await expectLater(
        a.update(bId, data),
        throwsA(JournalRejection.notFound),
      );
      store.startSession(a);
      await store.loadYear(2026);
      expect(store.byDate(data.entryDate)!.id, isNot(bId));
      expect(store.entries, hasLength(9));
    },
  );

  test('GET lama tidak mengganti tahun atau sesi baru', () async {
    gateway.delay = const Duration(milliseconds: 10);
    final oldYear = store.loadYear(2026);
    gateway.delay = Duration.zero;
    await store.loadYear(2025);
    await oldYear;
    expect(store.year, 2025);
    expect(store.entries, isEmpty);
    final oldSession = store.loadYear(2026);
    store.clear();
    store.startSession(database.forAccount(demoB));
    await store.loadYear(2026);
    await oldSession;
    expect(store.entries, isEmpty);
    expect(store.loadState, JournalLoadState.ready);
  });
}
