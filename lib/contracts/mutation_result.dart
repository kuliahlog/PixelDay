import 'package:pixelday/contracts/journal_gateway.dart';

enum MutationStatus { synced, savedNeedsRefresh, rejected, unknown }

/// [id] dan [entryDate] hanya tersedia setelah konfirmasi mutasi.
final class MutationResult {
  const MutationResult.confirmed(
    String this.id,
    String this.entryDate, {
    required bool synced,
  }) : status = synced
           ? MutationStatus.synced
           : MutationStatus.savedNeedsRefresh,
       reason = null;

  const MutationResult.rejected(JournalRejection this.reason)
    : status = MutationStatus.rejected,
      id = null,
      entryDate = null;

  const MutationResult.unknown()
    : status = MutationStatus.unknown,
      id = null,
      entryDate = null,
      reason = null;

  final MutationStatus status;
  final JournalRejection? reason;
  final String? id;
  final String? entryDate;
}
