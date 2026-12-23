import 'package:intl/intl.dart';

class DateUtilsWib {
  DateUtilsWib._();

  static DateTime nowWib() {
    final utcNow = DateTime.now().toUtc();
    return utcNow.add(const Duration(hours: 7));
  }

  static DateTime todayWib() {
    final now = nowWib();
    return DateTime(now.year, now.month, now.day);
  }

  static String formatApiDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseApiDate(String raw) {
    final parts = raw.trim().split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static String formatReadableDate(String raw) {
    final parsed = parseApiDate(raw);
    if (parsed == null) return raw;
    try {
      return DateFormat('d MMM yyyy', 'id_ID').format(parsed);
    } catch (_) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
      ];
      return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
    }
  }

  static String formatTodayBanner() {
    final now = todayWib();
    const days = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
    ];
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  static String wateringStatusLabel(int selisihHari) {
    if (selisihHari < 0) return 'Telat ${selisihHari.abs()} hari';
    if (selisihHari == 0) return 'Siram hari ini';
    if (selisihHari == 1) return 'Siram besok';
    return '$selisihHari hari lagi';
  }
}
