class DateExtractionResult {
  const DateExtractionResult({
    required this.date,
    required this.remainingText,
    required this.explicitlyMatched,
  });

  final DateTime date;
  final String remainingText;
  final bool explicitlyMatched;
}

abstract final class DateExtractor {
  static const Map<String, int> _weekdays = {
    'lunes': DateTime.monday,
    'martes': DateTime.tuesday,
    'miercoles': DateTime.wednesday,
    'jueves': DateTime.thursday,
    'viernes': DateTime.friday,
    'sabado': DateTime.saturday,
    'domingo': DateTime.sunday,
  };

  /// Extrae la fecha del texto normalizado y devuelve el texto sin el token de fecha.
  static DateExtractionResult extract(
    String normalizedText, {
    DateTime? reference,
  }) {
    final now = reference ?? DateTime.now();

    // 1. Fecha explícita dd/MM o dd/MM/yyyy o dd-MM
    final explicitRegex = RegExp(r'\b(\d{1,2})[/-](\d{1,2})(?:[/-](\d{2,4}))?\b');
    final explicitMatch = explicitRegex.firstMatch(normalizedText);
    if (explicitMatch != null) {
      final day = int.tryParse(explicitMatch.group(1)!) ?? now.day;
      final month = int.tryParse(explicitMatch.group(2)!) ?? now.month;
      var year = now.year;
      final rawYear = explicitMatch.group(3);
      if (rawYear != null) {
        final parsedYear = int.tryParse(rawYear) ?? now.year;
        year = parsedYear < 100 ? 2000 + parsedYear : parsedYear;
      }
      if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
        final maxDay = DateTime(year, month + 1, 0).day;
        final dt = DateTime(year, month, day.clamp(1, maxDay), now.hour, now.minute);
        final remaining = normalizedText
            .replaceRange(explicitMatch.start, explicitMatch.end, ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        return DateExtractionResult(
          date: dt,
          remainingText: remaining,
          explicitlyMatched: true,
        );
      }
    }

    // 2. Palabras relativas: antier / anteayer / ayer / hoy
    final relativePatterns = <RegExp, int>{
      RegExp(r'\b(antier|anteayer)\b'): 2,
      RegExp(r'\bayer\b'): 1,
      RegExp(r'\bhoy\b'): 0,
    };

    for (final entry in relativePatterns.entries) {
      final match = entry.key.firstMatch(normalizedText);
      if (match != null) {
        final dt = now.subtract(Duration(days: entry.value));
        final remaining = normalizedText
            .replaceRange(match.start, match.end, ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        return DateExtractionResult(
          date: dt,
          remainingText: remaining,
          explicitlyMatched: true,
        );
      }
    }

    // 3. Días de la semana (última ocurrencia hacia atrás)
    for (final entry in _weekdays.entries) {
      final regex = RegExp('\\b(?:el\\s+)?${entry.key}\\b');
      final match = regex.firstMatch(normalizedText);
      if (match != null) {
        var diff = now.weekday - entry.value;
        if (diff <= 0) diff += 7;
        final dt = now.subtract(Duration(days: diff));
        final remaining = normalizedText
            .replaceRange(match.start, match.end, ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        return DateExtractionResult(
          date: dt,
          remainingText: remaining,
          explicitlyMatched: true,
        );
      }
    }

    return DateExtractionResult(
      date: now,
      remainingText: normalizedText,
      explicitlyMatched: false,
    );
  }
}
