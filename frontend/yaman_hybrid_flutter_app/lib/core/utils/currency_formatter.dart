import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  static const String _defaultCurrency = 'SAR';
  static const Locale _arabicLocale = Locale('ar', 'SA');

  /// Format a number as currency in Saudi Riyals
  static String formatSAR(double amount, {bool symbol = true}) {
    try {
      final formatter = NumberFormat.simpleCurrency(
        locale: 'ar_SA',
        name: _defaultCurrency,
      );
      final formatted = formatter.format(amount);
      return symbol ? formatted : formatted.replaceAll('ر.س.‏', '');
    } catch (e) {
      return '${amount.toStringAsFixed(2)} $_defaultCurrency';
    }
  }

  /// Format a number as currency with custom locale
  static String formatCurrency(
    double amount, {
    String currencyCode = 'SAR',
    Locale locale = _arabicLocale,
    int decimalDigits = 2,
  }) {
    try {
      final formatter = NumberFormat.simpleCurrency(
        locale: 'ar_SA',
        name: currencyCode,
        decimalDigits: decimalDigits,
      );
      return formatter.format(amount);
    } catch (e) {
      return '${amount.toStringAsFixed(decimalDigits)} $currencyCode';
    }
  }

  /// Format a number without currency symbol
  static String formatNumber(double amount, {int decimalDigits = 2}) {
    final formatter = NumberFormat('###,###.##', 'ar_SA');
    return formatter.format(amount);
  }

  /// Parse a formatted currency string back to double
  static double parseCurrency(String value) {
    try {
      // Remove common currency symbols and whitespace
      String cleaned = value
          .replaceAll('ر.س.‏', '')
          .replaceAll('SAR', '')
          .replaceAll(',', '')
          .replaceAll('،', '')
          .trim();

      return double.parse(cleaned);
    } catch (e) {
      return 0.0;
    }
  }

  /// Format for display in UI (with 2 decimal places)
  static String displayPrice(double price) {
    return '${formatNumber(price)} ريال';
  }

  /// Format bulk quantities with suffix
  static String formatBulk(int quantity, String unit) {
    return '$quantity $unit';
  }
}
