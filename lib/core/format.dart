const _monthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];
const _monthsLong = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// 01 November 2026
String formatDateLong(DateTime d) =>
    '${_two(d.day)} ${_monthsLong[d.month - 1]} ${d.year}';

/// 01 Nov 2026
String formatDateShort(DateTime d) =>
    '${_two(d.day)} ${_monthsShort[d.month - 1]} ${d.year}';

/// 4,5 atau 5 (koma sebagai pemisah desimal, sesuai mockup)
String formatRating(double r) {
  final s = r % 1 == 0 ? r.toStringAsFixed(0) : r.toStringAsFixed(1);
  return s.replaceAll('.', ',');
}

/// 4,3 (selalu satu desimal, untuk rata-rata)
String formatAverage(double v) => v.toStringAsFixed(1).replaceAll('.', ',');