import 'package:intl/intl.dart';

class DateHelper {
  static String formatDate(DateTime date) {
    return DateFormat(
      'd MMMM yyyy',
      'id_ID',
    ).format(date);
  }

  static String today() {
    return DateFormat(
      'EEEE, d MMMM yyyy',
      'id_ID',
    ).format(DateTime.now());
  }

  static DateTime dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  static int remainingDays(DateTime deadline) {
    final now = DateTime.now();

    final todayUtc = DateTime.utc(
      now.year,
      now.month,
      now.day,
    );

    final deadlineUtc = DateTime.utc(
      deadline.year,
      deadline.month,
      deadline.day,
    );

    return deadlineUtc.difference(todayUtc).inDays;
  }

  static bool isOverdue(DateTime deadline) {
    return remainingDays(deadline) < 0;
  }

  static String deadlineLabel(DateTime deadline) {
    final days = remainingDays(deadline);

    if (days < 0) {
      return 'Terlambat ${days.abs()} hari';
    }

    if (days == 0) {
      return 'Hari ini';
    }

    if (days == 1) {
      return 'Besok';
    }

    return '$days hari lagi';
  }
}