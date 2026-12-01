import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static String dateTime(DateTime value) =>
      DateFormat('d MMM yyyy, h:mm a').format(value.toLocal());

  static String date(DateTime value) =>
      DateFormat('d MMM yyyy').format(value.toLocal());

  static String time(DateTime value) =>
      DateFormat('h:mm a').format(value.toLocal());

  static String weekday(DateTime value) => DateFormat('E').format(value);

  static String relative(DateTime value, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final local = value.toLocal();
    final difference = reference.difference(local);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(local.year, local.month, local.day);
    if (day == today) return 'Today, ${time(local)}';
    if (today.difference(day).inDays == 1) return 'Yesterday, ${time(local)}';
    return dateTime(local);
  }
}
