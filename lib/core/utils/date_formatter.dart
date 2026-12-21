// GoTrip - lib/core/utils/date_formatter.dart
import 'package:intl/intl.dart';

class GoTripDateFormatter {
  GoTripDateFormatter._();

  static final DateFormat _fullDate = DateFormat('d MMMM yyyy', 'id_ID');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _dayMonth = DateFormat('d MMM', 'id_ID');
  static final DateFormat _time = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

  /// "20 Oktober 2026"
  static String fullDate(DateTime date) => _fullDate.format(date);
  static String formatFull(DateTime date) => _fullDate.format(date);

  /// "20 Okt 2026"
  static String shortDate(DateTime date) => _shortDate.format(date);
  static String formatShort(DateTime date) => _shortDate.format(date);

  /// "Oktober 2026"
  static String monthYear(DateTime date) => _monthYear.format(date);

  /// "20 Okt"
  static String dayMonth(DateTime date) => _dayMonth.format(date);

  /// "14:30"
  static String time(DateTime date) => _time.format(date);

  /// "20 Okt 2026, 14:30"
  static String dateTime(DateTime date) => _dateTime.format(date);

  /// "2 Hari 1 Malam" from duration string
  static String formatDuration(String duration) => duration;

  /// Relative time: "5 menit yang lalu", "2 jam yang lalu"
  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit yang lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam yang lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari yang lalu';
    return shortDate(date);
  }
}

typedef DateFormatter = GoTripDateFormatter;
