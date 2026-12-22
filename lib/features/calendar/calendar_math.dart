const List<String> weekdayLabels = <String>[
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

const List<String> shortMonthLabels = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> fullMonthLabels = <String>[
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

bool isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

int daysInYear(int year) => isLeapYear(year) ? 366 : 365;

int daysInMonth(int year, int month) {
  if (month < 1 || month > 12) {
    throw RangeError.range(month, 1, 12, 'month');
  }
  return switch (month) {
    2 => isLeapYear(year) ? 29 : 28,
    4 || 6 || 9 || 11 => 30,
    _ => 31,
  };
}

bool isValidCalendarDate(int year, int month, int day) {
  if (year < 1 || month < 1 || month > 12 || day < 1) {
    return false;
  }
  return day <= daysInMonth(year, month);
}

/// Offset hari pertama bulan dengan minggu dimulai dari Senin (Senin = 0, Minggu = 6).
int mondayStartOffset(int year, int month) =>
    DateTime(year, month, 1).weekday - DateTime.monday;

/// Menghasilkan sel kalender kelipatan 7; nilai `null` adalah celah di luar bulan.
List<DateTime?> buildMonthCells(int year, int month) {
  final offset = mondayStartOffset(year, month);
  final totalDays = daysInMonth(year, month);
  final cells = <DateTime?>[
    for (var i = 0; i < offset; i++) null,
    for (var day = 1; day <= totalDays; day++) DateTime(year, month, day),
  ];
  final remainder = cells.length % 7;
  if (remainder != 0) {
    final trailing = 7 - remainder;
    for (var i = 0; i < trailing; i++) {
      cells.add(null);
    }
  }
  return cells;
}

bool isSameCalendarDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isFutureCalendarDate(DateTime date, DateTime today) {
  if (date.year != today.year) {
    return date.year > today.year;
  }
  if (date.month != today.month) {
    return date.month > today.month;
  }
  return date.day > today.day;
}

String formatCalendarLabel(DateTime date) =>
    '${date.day} ${fullMonthLabels[date.month - 1]} ${date.year}';

