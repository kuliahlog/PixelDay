import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/contracts/mutation_result.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/shared/dialogs/confirm_dialog.dart';
import 'package:pixelday/shared/feedback/state_panel.dart';
import 'package:pixelday/shared/mood/mood_style.dart';

const List<String> _indonesianMonths = <String>[
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatIndonesianDate(String isoDate) {
  final date = parseEntryDate(isoDate);
  return '${date.day} ${_indonesianMonths[date.month - 1]} ${date.year}';
}

class JournalDetail extends StatefulWidget {
  const JournalDetail({
    super.key,
    required this.entryId,
    required this.store,
    required this.onEdit,
    this.onDeleted,
    this.confirmDelete,
  });

  final String entryId;
  final JournalStore store;
  final Future<void> Function(String date, {String? id}) onEdit;
  final void Function(String deletedDate)? onDeleted;
  final Future<bool> Function(BuildContext context, JournalEntry entry)?
  confirmDelete;

  @override
  State<JournalDetail> createState() => _JournalDetailState();
}

class _JournalDetailState extends State<JournalDetail> {
  static const String _deletedMessage =
      'Jurnal dihapus. Tanggal ini bisa diisi kembali.';

  String? _errorMessage;
  bool _needsRefreshAfterDelete = false;
  bool _needsVerificationAfterUnknown = false;
  String? _pendingDeletedDate;

  Future<bool> _confirmDelete(BuildContext context, JournalEntry entry) {
    final override = widget.confirmDelete;
    if (override != null) {
      return override(context, entry);
    }
    return showConfirmDialog(
      context,
      title: 'Hapus jurnal ${formatIndonesianDate(entry.entryDate)}?',
      message: 'Cerita pada tanggal ini akan dihapus dari jurnalmu.',
      confirmLabel: 'Hapus',
      cancelLabel: 'Batal',
      destructive: true,
    );
  }

  Future<void> _handleDelete(JournalEntry entry) async {
    final approved = await _confirmDelete(context, entry);
    if (!approved || !mounted) {
      return;
    }

    setState(() {
      _errorMessage = null;
      _needsRefreshAfterDelete = false;
      _needsVerificationAfterUnknown = false;
    });

    final result = await widget.store.remove(entry.id);
    if (!mounted) {
      return;
    }

    switch (result.status) {
      case MutationStatus.synced:
        final deletedDate = result.entryDate ?? entry.entryDate;
        _notifyDeleted(deletedDate);
      case MutationStatus.savedNeedsRefresh:
        setState(() {
          _pendingDeletedDate = result.entryDate ?? entry.entryDate;
          _needsRefreshAfterDelete = true;
        });
      case MutationStatus.rejected:
        setState(() {
          _errorMessage = _mapRejectionMessage(result.reason);
        });
      case MutationStatus.unknown:
        setState(() {
          _needsVerificationAfterUnknown = true;
        });
    }
  }

  Future<void> _retryAfterDelete() async {
    await widget.store.retry();
    if (!mounted) {
      return;
    }
    if (widget.store.loadState == JournalLoadState.ready) {
      final deletedDate = _pendingDeletedDate ?? '';
      setState(() {
        _needsRefreshAfterDelete = false;
        _pendingDeletedDate = null;
      });
      _notifyDeleted(deletedDate);
    }
  }

  Future<void> _retryAfterUnknown() async {
    await widget.store.retry();
    if (!mounted) {
      return;
    }
    if (widget.store.loadState == JournalLoadState.ready) {
      setState(() {
        _needsVerificationAfterUnknown = false;
        if (widget.store.byId(widget.entryId) == null) {
          _errorMessage = 'Jurnal sudah tidak tersedia di daftar terbaru.';
        }
      });
    }
  }

  void _notifyDeleted(String deletedDate) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(const SnackBar(content: Text(_deletedMessage)));
    final callback = widget.onDeleted;
    if (callback != null) {
      callback(deletedDate);
      return;
    }
    Navigator.of(context).maybePop();
  }

  String _mapRejectionMessage(JournalRejection? reason) => switch (reason) {
    JournalRejection.notFound => 'Jurnal tidak ditemukan atau sudah dihapus.',
    JournalRejection.unauthorized => 'Akses ditolak. Silakan masuk kembali.',
    JournalRejection.busy =>
      'Sedang menyimpan perubahan lain. Coba sebentar lagi.',
    JournalRejection.verificationRequired =>
      'Perlu memeriksa data terbaru sebelum menghapus.',
    JournalRejection.dateConflict => 'Terjadi bentrok tanggal jurnal.',
    JournalRejection.invalidInput || null => 'Gagal menghapus jurnal.',
  };

  Widget _buildBody(BuildContext context) {
    if (_needsRefreshAfterDelete) {
      return StatePanel(
        message: 'Jurnal dihapus. Muat ulang kalender.',
        actionLabel: 'Muat ulang',
        onAction: _retryAfterDelete,
      );
    }

    if (_needsVerificationAfterUnknown || widget.store.needsVerification) {
      return StatePanel(
        message:
            'Koneksi terputus saat menghapus jurnal. Muat ulang untuk memeriksa status terbaru.',
        actionLabel: 'Muat ulang',
        onAction: _retryAfterUnknown,
      );
    }

    final entry = widget.store.byId(widget.entryId);
    if (entry == null) {
      if (_errorMessage != null) {
        return StatePanel(
          message: _errorMessage!,
          actionLabel: 'Kembali',
          onAction: () async {
            if (mounted) {
              await Navigator.of(this.context).maybePop();
            }
          },
        );
      }
      if (widget.store.loadState == JournalLoadState.loading) {
        return const StatePanel(
          message: 'Memuat jurnal…',
          loading: true,
        );
      }
      if (widget.store.loadState == JournalLoadState.failed) {
        return StatePanel(
          message: 'Gagal memuat jurnal.',
          actionLabel: 'Muat ulang',
          onAction: widget.store.retry,
        );
      }
      return StatePanel(
        message: 'Jurnal tidak ditemukan.',
        actionLabel: 'Kembali',
        onAction: () async {
          if (mounted) {
            await Navigator.of(this.context).maybePop();
          }
        },
      );
    }

    final mood = MoodStyle.fromCode(entry.mood);
    final isSaving = widget.store.isSaving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(PixelDaySpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatIndonesianDate(entry.entryDate),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: PixelDaySpacing.sm),
                Wrap(
                  spacing: PixelDaySpacing.sm,
                  runSpacing: PixelDaySpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PixelDaySpacing.md,
                        vertical: PixelDaySpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: mood.color,
                        borderRadius: BorderRadius.circular(
                          PixelDayRadius.pixel,
                        ),
                      ),
                      child: Text(
                        '${mood.emoji} ${mood.marker}',
                        style: const TextStyle(
                          color: PixelDayColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      mood.label,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: PixelDaySpacing.lg),
                Text(
                  entry.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: PixelDaySpacing.md),
                Text(
                  entry.body,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: PixelDaySpacing.lg),
                _DetailMetaRow(label: 'Aktivitas', value: entry.activity),
                const SizedBox(height: PixelDaySpacing.sm),
                _DetailMetaRow(label: 'Energi', value: '${entry.energy} / 5'),
              ],
            ),
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: PixelDaySpacing.md),
          Container(
            padding: const EdgeInsets.all(PixelDaySpacing.md),
            decoration: BoxDecoration(
              color: PixelDayColors.emptyCell,
              borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: PixelDayColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: PixelDaySpacing.lg),
        Wrap(
          spacing: PixelDaySpacing.sm,
          runSpacing: PixelDaySpacing.sm,
          children: [
            OutlinedButton(
              onPressed: isSaving
                  ? null
                  : () {
                      widget.onEdit(entry.entryDate, id: entry.id);
                    },
              child: const Text('Ubah'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: PixelDayColors.error,
                foregroundColor: PixelDayColors.onPrimary,
              ),
              onPressed: isSaving ? null : () => _handleDelete(entry),
              child: isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PixelDayColors.onPrimary,
                      ),
                    )
                  : const Text('Hapus'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Jurnal')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(PixelDaySpacing.lg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: PixelDayBreakpoints.maxFormWidth,
                  ),
                  child: _buildBody(context),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailMetaRow extends StatelessWidget {
  const _DetailMetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: PixelDaySpacing.sm,
      runSpacing: PixelDaySpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '$label:',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

