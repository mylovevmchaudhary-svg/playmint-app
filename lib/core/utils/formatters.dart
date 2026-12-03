import '../constants/app_constants.dart';

/// Formatting helpers for coin counters, INR equivalents, and dates.
class Formatters {
  const Formatters._();

  /// Formats an integer with comma separators (e.g. `1250` -> `1,250`).
  static String coins(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return negative ? '-$buffer' : buffer.toString();
  }

  /// Converts coins to INR string using [AppConstants.coinsPerInr].
  static String inrFromCoins(int coinsValue) {
    final rupees = coinsValue / AppConstants.coinsPerInr;
    return '₹${rupees.toStringAsFixed(2)}';
  }

  /// Formats a date as `yyyy-MM-dd` in local time.
  static String isoDate(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats a timestamp into a concise human-readable relative label.
  static String relativeTime(DateTime timestamp, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(timestamp);
    if (diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = timestamp.toLocal();
    return '${local.day} ${months[local.month - 1]}';
  }
}
