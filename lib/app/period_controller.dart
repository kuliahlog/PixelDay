import 'package:flutter/foundation.dart';

class PeriodController extends ChangeNotifier {
  PeriodController({DateTime Function()? nowProvider})
    : _nowProvider = nowProvider ?? DateTime.now {
    final now = _localDateOnly(_nowProvider());
    _today = now;
    _activeYear = now.year;
    _activeMonth = now.month;
  }

  static const List<String> _monthNames = <String>[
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

  static final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime Function() _nowProvider;

  late DateTime _today;
  late int _activeYear;
  late int _activeMonth;
  String? _filterStartDate;
  String? _filterEndDate;

  DateTime get today => _today;

  String get todayIso => _formatIso(_today);

  Duration get untilMidnight {
    final now = _nowProvider().toLocal();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  int get activeYear => _activeYear;

  int get activeMonth => _activeMonth;

  String get activeMonthLabel => '${_monthNames[_activeMonth - 1]} $_activeYear';

  String? get filterStartDate => _filterStartDate;

  String? get filterEndDate => _filterEndDate;

  bool get hasCustomRange =>
      _filterStartDate != null && _filterEndDate != null;

  bool get canGoNextMonth =>
      _activeYear < _today.year ||
      (_activeYear == _today.year && _activeMonth < _today.month);

  bool canSelectMonth(int year, int month) {
    if (year < 1 || month < 1 || month > 12) {
      return false;
    }
    return year < _today.year || (year == _today.year && month <= _today.month);
  }

  void selectMonth(int year, int month) {
    if (!canSelectMonth(year, month)) {
      return;
    }
    final changed =
        _activeYear != year ||
        _activeMonth != month ||
        _filterStartDate != null ||
        _filterEndDate != null;
    if (!changed) {
      return;
    }
    _activeYear = year;
    _activeMonth = month;
    _filterStartDate = null;
    _filterEndDate = null;
    notifyListeners();
  }

  void previousMonth() {
    if (_activeMonth == 1) {
      selectMonth(_activeYear - 1, 12);
      return;
    }
    selectMonth(_activeYear, _activeMonth - 1);
  }

  void nextMonth() {
    if (!canGoNextMonth) {
      return;
    }
    if (_activeMonth == 12) {
      selectMonth(_activeYear + 1, 1);
      return;
    }
    selectMonth(_activeYear, _activeMonth + 1);
  }

  void goToToday() {
    selectMonth(_today.year, _today.month);
  }

  void refreshToday() {
    final nextToday = _localDateOnly(_nowProvider());
    if (nextToday == _today) {
      return;
    }
    _today = nextToday;
    notifyListeners();
  }

  bool setDateRange(String startIso, String endIso) {
    final start = _parseStrictIsoDate(startIso);
    final end = _parseStrictIsoDate(endIso);
    if (start == null || end == null) {
      return false;
    }
    final inActiveMonth =
        start.year == _activeYear &&
        start.month == _activeMonth &&
        end.year == _activeYear &&
        end.month == _activeMonth;
    if (!inActiveMonth || start.isAfter(end) || end.isAfter(_today)) {
      return false;
    }
    final normalizedStart = _formatIso(start);
    final normalizedEnd = _formatIso(end);
    if (_filterStartDate == normalizedStart &&
        _filterEndDate == normalizedEnd) {
      return true;
    }
    _filterStartDate = normalizedStart;
    _filterEndDate = normalizedEnd;
    notifyListeners();
    return true;
  }

  void resetRange() {
    if (!hasCustomRange) {
      return;
    }
    _filterStartDate = null;
    _filterEndDate = null;
    notifyListeners();
  }

  void resetForLogout() {
    selectMonth(_today.year, _today.month);
  }

  static DateTime _localDateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String _formatIso(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime? _parseStrictIsoDate(String value) {
    final match = _isoDatePattern.firstMatch(value);
    if (match == null) {
      return null;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }
}
