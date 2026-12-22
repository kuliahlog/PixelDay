import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/features/detail/journal_detail.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/mock/journal_seed.dart';
import 'package:pixelday/mock/mock_journal_gateway.dart';
import 'package:pixelday/shared/dialogs/confirm_dialog.dart';

class _RejectingRemoveGateway implements JournalGateway {
  _RejectingRemoveGateway({
    required this.entry,
    required this.rejection,
  });

  final JournalEntry entry;
  final JournalRejection rejection;
  int removeCalls = 0;

  @override
  Future<List<JournalEntry>> listYear(int year) async => [entry];

  @override
  Future<JournalEntry> create(JournalDraft draft) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> update(String id, JournalDraft draft) =>
      throw UnimplementedError();

  @override
  Future<String> remove(String id) async {
    removeCalls++;
    throw rejection;
  }
}

class _SingleEntryGateway implements JournalGateway {
  _SingleEntryGateway(this.entry);

  JournalEntry? entry;

  @override
  Future<List<JournalEntry>> listYear(int year) async =>
      entry == null ? const [] : [entry!];

  @override
  Future<JournalEntry> create(JournalDraft draft) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> update(String id, JournalDraft draft) =>
      throw UnimplementedError();

  @override
  Future<String> remove(String id) async {
    final removed = entry!.id;
    entry = null;
    return removed;
  }
}

void main() {
  group('ConfirmDialog', () {
    testWidgets('returns false on Batal, true on confirm, and false on barrier tap', (
      tester,
    ) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    lastResult = await showConfirmDialog(
                      context,
                      title: 'Hapus jurnal 5 Desember 2026?',
                      message: 'Cerita ini akan dihapus.',
                      confirmLabel: 'Hapus',
                      cancelLabel: 'Batal',
                      destructive: true,
                    );
                  },
                  child: const Text('Buka'),
                ),
              ),
            ),
          ),
        ),
      );

      // Cancel via Batal button.
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);

      // Confirm via Hapus button.
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);

      // Dismiss via barrier tap returns false.
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);
    });

    testWidgets('renders cleanly at 320x640 with 1.3x text scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: const Scaffold(
            body: ConfirmDialog(
              title: 'Hapus jurnal 21 Desember 2026?',
              message: 'Cerita pada tanggal ini akan dihapus dari jurnalmu.',
              confirmLabel: 'Hapus',
              cancelLabel: 'Batal',
              destructive: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('JournalDetail (U05 & U06)', () {
    testWidgets('displays all six fields and passes id and date to onEdit', (
      tester,
    ) async {
      final db = MockJournalDatabase();
      final gateway = db.forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);

      String? editedDate;
      String? editedId;

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: 'seed-2026-12-05',
            store: store,
            onEdit: (date, {id}) async {
              editedDate = date;
              editedId = id;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('5 Desember 2026'), findsOneWidget);
      expect(find.text('Senang'), findsOneWidget);
      expect(find.text('Bertemu teman'), findsOneWidget);
      expect(find.text('Sempat mengobrol.'), findsOneWidget);
      expect(find.text('Jalan kaki'), findsOneWidget);
      expect(find.text('4 / 5'), findsOneWidget);

      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();

      expect(editedDate, '2026-12-05');
      expect(editedId, 'seed-2026-12-05');
    });

    testWidgets('cancel delete does not remove entry; confirm removes once (U06)', (
      tester,
    ) async {
      final db = MockJournalDatabase();
      final gateway = db.forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);

      String? deletedDate;

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: 'seed-2026-12-05',
            store: store,
            onEdit: (date, {id}) async {},
            onDeleted: (date) => deletedDate = date,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open dialog and cancel.
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus jurnal 5 Desember 2026?'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(gateway.writeCount, 0);
      expect(store.byId('seed-2026-12-05'), isNotNull);
      expect(deletedDate, isNull);

      // Open dialog and confirm.
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(ConfirmDialog),
          matching: find.text('Hapus'),
        ),
      );
      await tester.pumpAndSettle();

      expect(gateway.writeCount, 1);
      expect(store.byId('seed-2026-12-05'), isNull);
      expect(deletedDate, '2026-12-05');
      expect(
        find.text('Jurnal dihapus. Tanggal ini bisa diisi kembali.'),
        findsOneWidget,
      );
    });

    testWidgets('deleting the last entry leaves store empty', (tester) async {
      final onlyEntry = journalSeed[demoA]!.first;
      final store = JournalStore(_SingleEntryGateway(onlyEntry));
      await store.loadYear(2026);

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: onlyEntry.id,
            store: store,
            onEdit: (date, {id}) async {},
            confirmDelete: (_, _) async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(store.entries, isEmpty);
    });

    testWidgets('savedNeedsRefresh retries GET only without duplicate DELETE', (
      tester,
    ) async {
      final db = MockJournalDatabase();
      final gateway = db.forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);

      String? deletedDate;
      gateway.failNextRead = true;

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: 'seed-2026-12-05',
            store: store,
            onEdit: (date, {id}) async {},
            onDeleted: (date) => deletedDate = date,
            confirmDelete: (_, _) async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(gateway.writeCount, 1);
      expect(deletedDate, isNull);
      expect(find.text('Jurnal dihapus. Muat ulang kalender.'), findsOneWidget);
      expect(
        find.text('Jurnal dihapus. Tanggal ini bisa diisi kembali.'),
        findsNothing,
      );

      final readsBeforeRetry = gateway.readCount;
      await tester.tap(find.text('Muat ulang'));
      await tester.pumpAndSettle();

      expect(gateway.writeCount, 1);
      expect(gateway.readCount, readsBeforeRetry + 1);
      expect(deletedDate, '2026-12-05');
    });

    testWidgets('rejected delete shows error and never shows success', (
      tester,
    ) async {
      final entry = journalSeed[demoA]!.first;
      for (final rejection in [
        JournalRejection.notFound,
        JournalRejection.unauthorized,
      ]) {
        final gateway = _RejectingRemoveGateway(
          entry: entry,
          rejection: rejection,
        );
        final store = JournalStore(gateway);
        await store.loadYear(2026);

        var deletedCalled = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: PixelDayTheme.light(),
            home: JournalDetail(
              key: ValueKey(rejection),
              entryId: entry.id,
              store: store,
              onEdit: (date, {id}) async {},
              onDeleted: (_) => deletedCalled = true,
              confirmDelete: (_, _) async => true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();

        expect(gateway.removeCalls, 1);
        expect(deletedCalled, isFalse);
        expect(
          find.text('Jurnal dihapus. Tanggal ini bisa diisi kembali.'),
          findsNothing,
        );
        expect(
          rejection == JournalRejection.notFound
              ? find.textContaining('tidak ditemukan')
              : find.textContaining('Akses ditolak'),
          findsOneWidget,
        );
      }
    });

    testWidgets('unknown delete shows verification recovery panel', (
      tester,
    ) async {
      final db = MockJournalDatabase();
      final gateway = db.forAccount(demoA);
      final store = JournalStore(gateway);
      await store.loadYear(2026);

      gateway.nextWriteFailure = MockWriteFailure.timeoutAfterCommit;
      var deletedCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: 'seed-2026-12-05',
            store: store,
            onEdit: (date, {id}) async {},
            onDeleted: (_) => deletedCalled = true,
            confirmDelete: (_, _) async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(gateway.writeCount, 1);
      expect(deletedCalled, isFalse);
      expect(
        find.text('Jurnal dihapus. Tanggal ini bisa diisi kembali.'),
        findsNothing,
      );
      expect(find.text('Muat ulang'), findsOneWidget);

      await tester.tap(find.text('Muat ulang'));
      await tester.pumpAndSettle();

      expect(gateway.writeCount, 1);
      expect(store.needsVerification, isFalse);
    });

    testWidgets('shows missing state for unknown entry ID', (tester) async {
      final db = MockJournalDatabase();
      final store = JournalStore(db.forAccount(demoA));
      await store.loadYear(2026);

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: 'tidak-ada',
            store: store,
            onEdit: (date, {id}) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jurnal tidak ditemukan.'), findsOneWidget);
    });

    testWidgets('renders cleanly at 320x640 with 1.3x text scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final db = MockJournalDatabase();
      final store = JournalStore(db.forAccount(demoA));
      await store.loadYear(2026);

      await tester.pumpWidget(
        MaterialApp(
          theme: PixelDayTheme.light(),
          home: JournalDetail(
            entryId: 'seed-2026-12-05',
            store: store,
            onEdit: (date, {id}) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

