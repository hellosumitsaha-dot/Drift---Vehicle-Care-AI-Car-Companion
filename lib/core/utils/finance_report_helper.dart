import '../models/vehicle_model.dart';
import 'date_helpers.dart';

class MonthlyBucket {
  final DateTime month;
  final double total;
  final int count;

  const MonthlyBucket({
    required this.month,
    required this.total,
    required this.count,
  });
}

/// Computes per-vehicle monthly repair/work expense reports from [ServiceRecord]s.
class FinanceReportHelper {
  FinanceReportHelper._();

  static DateTime _monthKey(DateTime dt) => DateTime(dt.year, dt.month, 1);

  /// Returns records belonging strictly to [vehicleId] within [month]'s year & month,
  /// sorted newest first.
  static List<ServiceRecord> recordsForMonth(
    List<ServiceRecord> records,
    DateTime month,
  ) {
    final target = _monthKey(month);
    final filtered = records.where((r) {
      final dt = DateHelpers.parseIsoDate(r.serviceDate);
      if (dt == null) return false;
      return dt.year == target.year && dt.month == target.month;
    }).toList();

    filtered.sort((a, b) {
      final da = DateHelpers.parseIsoDate(a.serviceDate) ?? DateTime(1970);
      final db = DateHelpers.parseIsoDate(b.serviceDate) ?? DateTime(1970);
      return db.compareTo(da);
    });
    return filtered;
  }

  /// Total cost spent across [records] in [month].
  static double totalForMonth(List<ServiceRecord> records, DateTime month) {
    return recordsForMonth(records, month)
        .fold<double>(0.0, (sum, r) => sum + r.costAmount);
  }

  /// Total cost across all recorded repair/work sessions for the vehicle.
  static double totalAllTime(List<ServiceRecord> records) {
    return records.fold<double>(0.0, (sum, r) => sum + r.costAmount);
  }

  /// Builds 6 chronological monthly buckets ending at [anchorMonth].
  static List<MonthlyBucket> lastSixMonths(
    List<ServiceRecord> records, {
    DateTime? anchorMonth,
  }) {
    final anchor = _monthKey(anchorMonth ?? DateTime.now());
    return List.generate(6, (index) {
      final offset = 5 - index;
      final month = DateTime(anchor.year, anchor.month - offset, 1);
      final items = recordsForMonth(records, month);
      final total = items.fold<double>(0.0, (sum, r) => sum + r.costAmount);
      return MonthlyBucket(month: month, total: total, count: items.length);
    });
  }
}
