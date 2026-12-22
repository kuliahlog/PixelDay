import 'package:pixelday/contracts/journal_draft.dart';

String dateLabel(String iso) {
  const months = [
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
  final date = parseEntryDate(iso);
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
