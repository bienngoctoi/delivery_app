import 'package:intl/intl.dart';

class Formatter {
  static String formatCurrency(
    dynamic amount, {
    String suffix = ' đ',
    String error = '#',
  }) {
    try {
      num value;
      if (amount is num) {
        value = amount;
      } else {
        value = num.parse(amount.toString());
      }

      return '${NumberFormat('#,###', 'vi_VN').format(value)}$suffix';
    } catch (_) {
      return '$error$suffix';
    }
  }

  static String formatDistance(Object? distanceInMeters) {
    try {
      final meters = distanceInMeters is num
          ? distanceInMeters
          : num.parse(distanceInMeters.toString());
      if (meters < 1000) {
        return '${meters.toStringAsFixed(0)} m';
      } else {
        double km = meters / 1000;
        String kmStr = km.toStringAsFixed(2);

        if (kmStr.contains('.')) {
          kmStr = kmStr.replaceFirst(RegExp(r'0+$'), '');
          kmStr = kmStr.replaceFirst(RegExp(r'\.$'), '');
        }

        return '$kmStr km';
      }
    } catch (_) {
      return '#m';
    }
  }
}

extension ObjectExt on Object {
  String toCurrencyFormat({
    String suffix = ' đ',
    String error = '#',
  }) {
    return Formatter.formatCurrency(
      this,
      suffix: suffix,
      error: error,
    );
  }

  String toEmptyCurrencyFormat() {
    return toCurrencyFormat(
      suffix: '',
      error: '',
    );
  }

  String toDistanceInMetterFormat() {
    return Formatter.formatDistance(this);
  }
}
