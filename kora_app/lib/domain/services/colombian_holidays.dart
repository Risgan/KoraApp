class ColombianHoliday {
  const ColombianHoliday({
    required this.date,
    required this.name,
    required this.isBridgeMonday,
  });

  final DateTime date;
  final String name;
  final bool isBridgeMonday;
}

/// Cálculo matemático 100% offline de los 18 festivos oficiales de Colombia
/// (Ley 51 de 1983 — Ley Emiliani + algoritmo de Pascua / Computus gregoriano).
abstract final class ColombianHolidays {
  static List<ColombianHoliday> forYear(int year) {
    final easter = _calculateEasterSunday(year);

    final holidays = <ColombianHoliday>[
      // --- 6 Festivos Fijos ---
      ColombianHoliday(
        date: DateTime(year, 1, 1),
        name: 'Año Nuevo',
        isBridgeMonday: DateTime(year, 1, 1).weekday == DateTime.monday,
      ),
      ColombianHoliday(
        date: DateTime(year, 5, 1),
        name: 'Día del Trabajo',
        isBridgeMonday: DateTime(year, 5, 1).weekday == DateTime.monday,
      ),
      ColombianHoliday(
        date: DateTime(year, 7, 20),
        name: 'Día de la Independencia',
        isBridgeMonday: DateTime(year, 7, 20).weekday == DateTime.monday,
      ),
      ColombianHoliday(
        date: DateTime(year, 8, 7),
        name: 'Batalla de Boyacá',
        isBridgeMonday: DateTime(year, 8, 7).weekday == DateTime.monday,
      ),
      ColombianHoliday(
        date: DateTime(year, 12, 8),
        name: 'Inmaculada Concepción',
        isBridgeMonday: DateTime(year, 12, 8).weekday == DateTime.monday,
      ),
      ColombianHoliday(
        date: DateTime(year, 12, 25),
        name: 'Navidad',
        isBridgeMonday: DateTime(year, 12, 25).weekday == DateTime.monday,
      ),

      // --- 7 Festivos Ley Emiliani (se trasladan al lunes siguiente) ---
      _emiliani(year, 1, 6, 'Día de los Reyes Magos'),
      _emiliani(year, 3, 19, 'Día de San José'),
      _emiliani(year, 6, 29, 'San Pedro y San Pablo'),
      _emiliani(year, 8, 15, 'Asunción de la Virgen'),
      _emiliani(year, 10, 12, 'Día de la Raza'),
      _emiliani(year, 11, 1, 'Todos los Santos'),
      _emiliani(year, 11, 11, 'Independencia de Cartagena'),

      // --- 5 Festivos Móviles basados en Pascua ---
      ColombianHoliday(
        date: _addDays(easter, -3),
        name: 'Jueves Santo',
        isBridgeMonday: false,
      ),
      ColombianHoliday(
        date: _addDays(easter, -2),
        name: 'Viernes Santo',
        isBridgeMonday: false,
      ),
      ColombianHoliday(
        date: _addDays(easter, 43),
        name: 'Ascensión del Señor',
        isBridgeMonday: true,
      ),
      ColombianHoliday(
        date: _addDays(easter, 64),
        name: 'Corpus Christi',
        isBridgeMonday: true,
      ),
      ColombianHoliday(
        date: _addDays(easter, 71),
        name: 'Sagrado Corazón de Jesús',
        isBridgeMonday: true,
      ),
    ];

    holidays.sort((a, b) => a.date.compareTo(b.date));
    return holidays;
  }

  static Map<DateTime, ColombianHoliday> mapForYear(int year) {
    final map = <DateTime, ColombianHoliday>{};
    for (final h in forYear(year)) {
      map[DateTime(h.date.year, h.date.month, h.date.day)] = h;
    }
    return map;
  }

  static List<ColombianHoliday> forMonth(int year, int month) {
    return forYear(year).where((h) => h.date.month == month).toList();
  }

  static ColombianHoliday _emiliani(int year, int month, int day, String name) {
    final original = DateTime(year, month, day);
    final shifted = _nextMondayOrSame(original);
    return ColombianHoliday(
      date: shifted,
      name: name,
      isBridgeMonday: true,
    );
  }

  static DateTime _nextMondayOrSame(DateTime date) {
    if (date.weekday == DateTime.monday) return date;
    final daysUntilMonday = (DateTime.monday - date.weekday + 7) % 7;
    return _addDays(date, daysUntilMonday);
  }

  static DateTime _addDays(DateTime base, int days) {
    return DateTime(base.year, base.month, base.day + days);
  }

  /// Algoritmo anónimo gregoriano (Meeus/Jones/Butcher) para el Domingo de Pascua.
  static DateTime _calculateEasterSunday(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }
}
