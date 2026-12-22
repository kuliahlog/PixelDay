import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/period_controller.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/contracts/mutation_result.dart';
import 'package:pixelday/features/editor/journal_form.dart';
import 'package:pixelday/features/journal/journal_store.dart';
import 'package:pixelday/shared/feedback/state_panel.dart';
import 'package:provider/provider.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({
    super.key,
    required this.date,
    this.id,
    this.confirmDiscard,
    this.onSaved,
  });

  final String date;
  final String? id;
  final Future<bool> Function(BuildContext)? confirmDiscard;
  final ValueChanged<MutationResult>? onSaved;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late final JournalStore _store = context.read<JournalStore>();
  late final JournalEntry? _original = widget.id == null
      ? null
      : _store.byId(widget.id!);
  bool _dirty = false;
  bool _busy = false;
  String? _error;
  JournalDraft? _uncertain;
  MutationResult? _confirmed;

  Future<void> _back() async {
    if (_busy) return;
    if (_confirmed != null) {
      _finish(_confirmed!);
      return;
    }
    if (_dirty) {
      final discard =
          await (widget.confirmDiscard?.call(context) ??
              showDialog<bool>(
                context: context,
                builder: (dialog) => AlertDialog(
                  title: const Text('Buang draf jurnal?'),
                  content: const Text('Perubahan di formulir akan hilang.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialog, true),
                      child: const Text('Buang'),
                    ),
                  ],
                ),
              ));
      if (discard != true || !mounted) return;
    }
    Navigator.pop(context);
  }

  void _finish(MutationResult result) {
    final date = parseEntryDate(result.entryDate!);
    context.read<PeriodController>().selectMonth(date.year, date.month);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.status == MutationStatus.synced
              ? 'Jurnal tersimpan.'
              : 'Jurnal tersimpan. Muat ulang kalender.',
        ),
      ),
    );
    if (widget.onSaved != null) {
      widget.onSaved!(result);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _save(JournalDraft draft) async {
    if (_busy || _confirmed != null || _uncertain != null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = widget.id == null
        ? await _store.create(draft)
        : await _store.update(widget.id!, draft);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result.status) {
      case MutationStatus.synced:
        _finish(result);
      case MutationStatus.savedNeedsRefresh:
        _confirmed = result;
      case MutationStatus.unknown:
        _uncertain = draft;
      case MutationStatus.rejected:
        _error = switch (result.reason) {
          JournalRejection.dateConflict => 'Sudah ada jurnal di tanggal ini. Pilih tanggal lain atau buka jurnal yang ada.',
          JournalRejection.notFound => 'Jurnal sudah tidak tersedia.',
          JournalRejection.unauthorized => 'Sesi berakhir. Masuk kembali.',
          JournalRejection.busy => 'Tunggu hingga proses sebelumnya selesai.',
          JournalRejection.verificationRequired =>
            'Periksa hasil simpan sebelumnya.',
          _ => 'Periksa kembali isian jurnal.',
        };
    }
  }

  Future<void> _check() async {
    if (_busy) return;
    setState(() => _busy = true);
    await _store.retry();
    if (!mounted) return;
    if (_store.loadState == JournalLoadState.ready) {
      final confirmed = _confirmed;
      if (confirmed != null) {
        _finish(
          MutationResult.confirmed(
            confirmed.id!,
            confirmed.entryDate!,
            synced: true,
          ),
        );
        return;
      }
      final draft = _uncertain!;
      final found = _store.byDate(draft.entryDate);
      if (found != null &&
          (widget.id == null || widget.id == found.id) &&
          mapEquals(found.draft.toJson(), draft.toJson())) {
        _finish(
          MutationResult.confirmed(found.id, found.entryDate, synced: true),
        );
        return;
      }
      // Setelah timeout edit lintas tahun, kembalikan sumber untuk retry manual.
      final source = context.read<PeriodController>().activeYear;
      if (_store.year != source) await _store.loadYear(source);
      if (!mounted) return;
      _uncertain = null;
      _error =
          'Perubahan belum ditemukan. Periksa draf sebelum menyimpan lagi.';
    }
    setState(() => _busy = false);
  }

  Widget? _feedback() {
    if (_confirmed != null || _uncertain != null) {
      return StatePanel(
        message: _confirmed != null
            ? 'Jurnal tersimpan. Muat ulang kalender.'
            : 'Hasil simpan belum pasti. Periksa jurnal sebelum mengirim lagi.',
        actionLabel: _confirmed != null ? 'Muat ulang' : 'Periksa jurnal',
        onAction: _check,
      );
    }
    if (_error == null) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(
          _error!,
          style: const TextStyle(color: PixelDayColors.error),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = context.watch<PeriodController>().today;
    return PopScope<void>(
      canPop: !_busy && !_dirty && _confirmed == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.id == null ? 'Tambah jurnal' : 'Ubah jurnal'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PixelDayBreakpoints.maxFormWidth,
              ),
              child: widget.id != null && _original == null
                  ? const StatePanel(message: 'Jurnal tidak ditemukan.')
                  : JournalForm(
                      date: widget.date,
                      today: today,
                      initial: _original?.draft,
                      onDirty: (dirty) => setState(() {
                        _dirty = dirty;
                        _error = null;
                      }),
                      onSave: _save,
                      locked: _busy || _confirmed != null || _uncertain != null,
                      feedback: _feedback(),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
