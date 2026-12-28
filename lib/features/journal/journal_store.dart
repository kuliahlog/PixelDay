import 'package:flutter/foundation.dart';
import 'package:pixelday/contracts/journal_draft.dart';
import 'package:pixelday/contracts/journal_entry.dart';
import 'package:pixelday/contracts/journal_gateway.dart';
import 'package:pixelday/contracts/mutation_result.dart';

enum JournalLoadState { idle, loading, ready, failed }

class JournalStore extends ChangeNotifier {
  JournalStore([this._gateway]);

  JournalGateway? _gateway;
  final _years = <int, List<JournalEntry>>{};
  final _stale = <int>{};
  int _session = 0;
  int _request = 0;
  int? _year;
  int? _verificationYear;
  bool _saving = false;
  MutationResult? _lastMutation;
  JournalLoadState _loadState = JournalLoadState.idle;

  int? get year => _year;
  JournalLoadState get loadState => _loadState;
  bool get isSaving => _saving;

  /// Hanya berubah saat gateway mengonfirmasi mutasi pada sesi ini.
  MutationResult? get lastMutation => _lastMutation;
  bool get needsVerification => _verificationYear != null;
  bool get hasStaleData => _years.containsKey(_year) && _stale.contains(_year);
  List<JournalEntry> get entries => _years[_year] ?? const [];
  JournalEntry? byId(String id) => entries.where((e) => e.id == id).firstOrNull;
  JournalEntry? byDate(String date) =>
      entries.where((e) => e.entryDate == date).firstOrNull;

  Future<void> loadYear(int year) async {
    await _read(year);
  }

  /// Setelah timeout, periksa tahun tujuan sebelum mengizinkan kirim ulang.
  Future<void> retry() async {
    final target = _year;
    if (target != null) await _read(target, force: true);
  }

  Future<bool> _read(int year, {bool force = false}) async {
    final gateway = _gateway;
    if (gateway == null) return false;
    if (year < 1 || year > 9999) throw RangeError.range(year, 1, 9999);
    final request = ++_request;
    _year = year;
    if (!force &&
        !needsVerification &&
        _years.containsKey(year) &&
        !_stale.contains(year)) {
      _loadState = JournalLoadState.ready;
      notifyListeners();
      return true;
    }
    _stale.add(year);
    _loadState = JournalLoadState.loading;
    notifyListeners();
    try {
      final pending = _verificationYear;
      if (pending != null && pending != year) {
        final verified = await gateway.listYear(pending);
        if (request != _request) return false;
        _years[pending] = List.unmodifiable(verified);
        _stale.remove(pending);
        _verificationYear = null;
      }
      final data = await gateway.listYear(year);
      if (request != _request) return false;
      _years[year] = List.unmodifiable(data);
      _stale.remove(year);
      if (_verificationYear == year) _verificationYear = null;
      _loadState = JournalLoadState.ready;
    } on Exception {
      if (request != _request) return false;
      _loadState = JournalLoadState.failed;
    }
    notifyListeners();
    return _loadState == JournalLoadState.ready;
  }

  Future<MutationResult> create(JournalDraft draft) => _mutate(draft: draft);
  Future<MutationResult> update(
    String id,
    JournalDraft draft, {
    DateTime? version,
  }) => _mutate(id: id, draft: draft, version: version);
  Future<MutationResult> remove(String id) => _mutate(id: id);

  Future<MutationResult> _mutate({
    String? id,
    JournalDraft? draft,
    DateTime? version,
  }) async {
    const signedOut = MutationResult.rejected(JournalRejection.unauthorized);
    final gateway = _gateway;
    if (gateway == null) return signedOut;
    if (_saving) return const MutationResult.rejected(JournalRejection.busy);
    if (needsVerification) {
      return const MutationResult.rejected(
        JournalRejection.verificationRequired,
      );
    }
    final previous = id == null ? null : byId(id);
    if (id != null && previous == null) {
      return const MutationResult.rejected(JournalRejection.notFound);
    }
    final source = previous == null ? null : _year;
    final date = draft?.entryDate ?? previous!.entryDate;
    final target = parseEntryDate(date).year;
    final session = _session;
    _saving = true;
    notifyListeners();
    try {
      JournalEntry? saved;
      final String confirmedId;
      try {
        if (draft == null) {
          confirmedId = await gateway.remove(id!);
        } else {
          if (id == null) {
            saved = await gateway.create(draft);
          } else if (gateway is VersionedJournalGateway) {
            saved = await gateway.update(
              id,
              draft,
              version: version ?? previous!.updatedAt,
            );
          } else {
            saved = await gateway.update(id, draft);
          }
          confirmedId = saved.id;
        }
      } on JournalRejection catch (reason) {
        if (session != _session) return signedOut;
        if (reason == JournalRejection.dateConflict) {
          _stale.add(target);
          if (_year == target) await _read(target, force: true);
        } else if ((reason == JournalRejection.notFound ||
                reason == JournalRejection.entryChanged) &&
            source != null) {
          await _read(source, force: true);
        }
        return MutationResult.rejected(reason);
      } on Exception {
        if (session != _session) return signedOut;
        // Respons bisa hilang meski mutasinya sudah diterapkan.
        _request++;
        _verificationYear = target;
        _year = target;
        _stale.add(target);
        if (source != null) _stale.add(source);
        _loadState = JournalLoadState.failed;
        return const MutationResult.unknown();
      }
      if (session != _session) return signedOut;
      if (source != null && source != target) _years.remove(source);
      // Jangan tampilkan satu entri sebagai data setahun penuh.
      final current = _years[target];
      if (current != null) {
        final updated = current.where((e) => e.id != confirmedId).toList();
        if (saved != null) updated.add(saved);
        updated.sort((a, b) => a.entryDate.compareTo(b.entryDate));
        _years[target] = List.unmodifiable(updated);
      }
      final synced = await _read(target, force: true);
      if (session != _session) return signedOut;
      final result = MutationResult.confirmed(
        confirmedId,
        date,
        synced: synced,
      );
      _lastMutation = result;
      return result;
    } finally {
      if (session == _session) {
        _saving = false;
        notifyListeners();
      }
    }
  }

  void startSession(JournalGateway gateway) {
    _reset(gateway);
    notifyListeners();
  }

  void clear() {
    _reset(null);
    notifyListeners();
  }

  void _reset(JournalGateway? gateway) {
    _session++;
    _request++;
    _gateway = gateway;
    _years.clear();
    _stale.clear();
    _year = null;
    _lastMutation = null;
    _verificationYear = null;
    _loadState = JournalLoadState.idle;
    _saving = false;
  }

  @override
  void dispose() {
    _reset(null);
    super.dispose();
  }
}
