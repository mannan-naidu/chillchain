class CurrencyUtils {
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';

  /// Format a number as currency with rupee symbol
  static String formatCurrency(double amount, {int decimalPlaces = 2}) {
    return '$currencySymbol${amount.toStringAsFixed(decimalPlaces)}';
  }

  /// Format a number as currency with rupee symbol and no decimal places
  static String formatCurrencyNoDecimal(double amount) {
    return '$currencySymbol${amount.round()}';
  }

  /// Get the currency symbol
  static String get symbol => currencySymbol;

  /// Get the currency code
  static String get code => currencyCode;
}
