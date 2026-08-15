import 'package:intl/intl.dart';

/// Date formatting extensions
extension DateTimeExtensions on DateTime {
  /// Format as dd/MM/yyyy
  String get formattedDate => DateFormat('dd/MM/yyyy').format(this);

  /// Format as HH:mm
  String get formattedTime => DateFormat('HH:mm').format(this);

  /// Format as dd/MM/yyyy HH:mm
  String get formattedDateTime => DateFormat('dd/MM/yyyy HH:mm').format(this);

  /// Format as month name (e.g., "Tháng 1")
  String get monthName => 'Tháng ${month}';

  /// Start of day
  DateTime get startOfDay => DateTime(year, month, day);

  /// End of day
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Start of month
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// End of month
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59);
}

/// String extensions
extension StringExtensions on String {
  /// Capitalize first letter
  String get capitalized {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Check if empty or null
  bool get isNullOrEmpty => isEmpty;
}

/// num extensions
extension NumExtensions on num {
  /// Format as currency (VND)
  String get asCurrency {
    final formatter = NumberFormat.currency(symbol: '', decimalDigits: 0);
    return '${formatter.format(this)} đ';
  }

  /// Format with decimal digits
  String formatAs({int decimalDigits = 2}) {
    final formatter = NumberFormat.decimalPattern()
      ..minimumFractionDigits = decimalDigits
      ..maximumFractionDigits = decimalDigits;
    return formatter.format(this);
  }
}

/// Double extensions
extension DoubleExtensions on double {
  /// Format as currency (VND)
  String get asCurrency => asDouble.asCurrency;

  double get asDouble => this;
}