class AmountExtractionResult {
  const AmountExtractionResult({
    required this.amount,
    required this.remainingText,
  });

  final int amount;
  final String remainingText;
}

abstract final class AmountExtractor {
  /// Extrae un monto en COP desde texto normalizado:
  /// - "20mil", "20 mil", "20.5mil", "20,5 mil"
  /// - "14.5k", "14,5k", "35k"
  /// - "1.2m", "2millones", "1,5 millones"
  /// - "$185.000", "185.000", "1.250.000"
  /// - "$185000", "185000", "25000"
  static AmountExtractionResult? extract(String normalizedText) {
    // 1. Millones: "1.2m", "2 millones", "1,5m", "1 millon"
    final millionRegex = RegExp(
      r'(?<![a-z0-9])\$?\s*(\d+(?:[.,]\d+)?)\s*(?:millones|millon|m\b)',
    );
    final millionMatch = millionRegex.firstMatch(normalizedText);
    if (millionMatch != null) {
      final numVal = _parseDecimal(millionMatch.group(1)!);
      if (numVal != null && numVal > 0) {
        return AmountExtractionResult(
          amount: (numVal * 1000000).round(),
          remainingText: _stripMatch(normalizedText, millionMatch),
        );
      }
    }

    // 2. Miles con "mil" o "k": "20mil", "14.5k", "20,5 mil"
    final thousandRegex = RegExp(
      r'(?<![a-z0-9])\$?\s*(\d+(?:[.,]\d+)?)\s*(?:mil\b|k\b)',
    );
    final thousandMatch = thousandRegex.firstMatch(normalizedText);
    if (thousandMatch != null) {
      final numVal = _parseDecimal(thousandMatch.group(1)!);
      if (numVal != null && numVal > 0) {
        return AmountExtractionResult(
          amount: (numVal * 1000).round(),
          remainingText: _stripMatch(normalizedText, thousandMatch),
        );
      }
    }

    // 3. Separador de miles con punto o coma: "$185.000", "1.250.000", "185,000"
    final groupedRegex = RegExp(r'(?<![a-z0-9])\$?\s*(\d{1,3}(?:[.,]\d{3})+)\b');
    final groupedMatch = groupedRegex.firstMatch(normalizedText);
    if (groupedMatch != null) {
      final digits = groupedMatch.group(1)!.replaceAll(RegExp(r'[.,]'), '');
      final val = int.tryParse(digits);
      if (val != null && val > 0) {
        return AmountExtractionResult(
          amount: val,
          remainingText: _stripMatch(normalizedText, groupedMatch),
        );
      }
    }

    // 4. Entero directo >= 100 (ej. "185000", "25000", "500")
    final plainRegex = RegExp(r'(?<![a-z0-9])\$?\s*(\d{3,9})\b');
    final plainMatch = plainRegex.firstMatch(normalizedText);
    if (plainMatch != null) {
      final val = int.tryParse(plainMatch.group(1)!);
      if (val != null && val > 0) {
        return AmountExtractionResult(
          amount: val,
          remainingText: _stripMatch(normalizedText, plainMatch),
        );
      }
    }

    return null;
  }

  static double? _parseDecimal(String raw) {
    return double.tryParse(raw.replaceAll(',', '.'));
  }

  static String _stripMatch(String text, RegExpMatch match) {
    return text
        .replaceRange(match.start, match.end, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
