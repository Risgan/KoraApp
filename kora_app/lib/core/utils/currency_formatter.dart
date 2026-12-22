import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _copFormatter = NumberFormat('#,##0', 'es_CO');

  /// Formatea un entero COP: 1250000 -> "$1.250.000", -20000 -> "-$20.000"
  static String format(int amount, {bool showPlus = false}) {
    final isNeg = amount < 0;
    final formatted = _copFormatter.format(amount.abs()).replaceAll(',', '.');
    if (isNeg) return '-\$$formatted';
    if (showPlus && amount > 0) return '+\$$formatted';
    return '\$$formatted';
  }

  /// Formato compacto para ejes de gráficos y badges: 200000 -> "$200k", 1500000 -> "$1.5M"
  static String formatCompact(int amount) {
    final sign = amount < 0 ? '-' : '';
    final abs = amount.abs();
    if (abs >= 1000000) {
      final millions = abs / 1000000.0;
      final str = millions == millions.roundToDouble()
          ? millions.toInt().toString()
          : millions.toStringAsFixed(1);
      return '$sign\$${str}M';
    }
    if (abs >= 1000) {
      final thousands = abs / 1000.0;
      final str = thousands == thousands.roundToDouble()
          ? thousands.toInt().toString()
          : thousands.toStringAsFixed(1);
      return '$sign\$${str}k';
    }
    return '$sign\$$abs';
  }

  /// Parsea un string ingresado en un TextField a entero COP
  static int parseDigits(String input) {
    final digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }
}
