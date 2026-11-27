import 'package:intl/intl.dart';

/// Shared date, renewal countdown, and currency formatting utilities.
class DateHelpers {
  DateHelpers._();

  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('d MMM yyyy');
  static final DateFormat _shortMonthFormat = DateFormat('MMM');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final NumberFormat _inrFormat = NumberFormat('#,##0', 'en_IN');

  /// Parses an ISO date string (`YYYY-MM-DD` or full ISO8601) into local calendar date.
  static DateTime? parseIsoDate(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == 'N/A' || trimmed == 'Pending') return null;
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  /// Formats [date] as `YYYY-MM-DD`.
  static String toIsoDate(DateTime date) {
    return _isoFormat.format(DateTime(date.year, date.month, date.day));
  }

  /// Formats an ISO date string nicely for display (e.g. `12 Dec 2026`).
  static String formatDisplayDate(String? isoDate) {
    final dt = parseIsoDate(isoDate);
    if (dt == null) return 'Not set';
    return _displayFormat.format(dt);
  }

  /// Returns integer days remaining from today until [isoDate], or `null` if unset.
  static int? daysLeftUntil(String? isoDate, {DateTime? now}) {
    final target = parseIsoDate(isoDate);
    if (target == null) return null;
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    return target.difference(today).inDays;
  }

  /// Returns a crisp, human-readable countdown string for checkups or renewals.
  static String formatTimeLeft(String? isoDate, {DateTime? now}) {
    final days = daysLeftUntil(isoDate, now: now);
    if (days == null) return 'Not set';
    if (days < 0) {
      final overdue = days.abs();
      return overdue == 1 ? 'Expired 1d ago' : 'Expired ${overdue}d ago';
    }
    if (days == 0) return 'Due today';
    if (days == 1) return '1 day left';
    if (days < 45) return '$days days left';
    if (days < 365) {
      final months = days ~/ 30;
      final remDays = days % 30;
      return remDays == 0 ? '${months}m left' : '${months}m ${remDays}d left';
    }
    final years = days ~/ 365;
    final months = (days % 365) ~/ 30;
    return months == 0 ? '${years}y left' : '${years}y ${months}m left';
  }

  /// Formats a rupee currency value cleanly (e.g. `₹ 4,500`).
  static String formatCurrency(num amount) {
    return '₹ ${_inrFormat.format(amount.round())}';
  }

  static String formatMonthYear(DateTime month) {
    return _monthYearFormat.format(month);
  }

  static String formatShortMonth(DateTime month) {
    return _shortMonthFormat.format(month);
  }
}
