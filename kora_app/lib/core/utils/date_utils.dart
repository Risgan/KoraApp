abstract final class KoraDateUtils {
  static const List<String> monthNamesShort = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  static const List<String> monthNamesFull = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const List<String> weekdayNamesShort = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  static String monthShort(int month) =>
      monthNamesShort[(month - 1).clamp(0, 11)];

  static String monthFull(int month) =>
      monthNamesFull[(month - 1).clamp(0, 11)];

  static String monthYearShort(int year, int month) =>
      '${monthShort(month)} $year';

  static String monthYearFull(int year, int month) =>
      '${monthFull(month)} $year';

  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String relativeDayLabel(int epochMillis, {DateTime? reference}) {
    final now = reference ?? DateTime.now();
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMillis);
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    if (diff == 2) return 'Antier';
    return '${dt.day} ${monthShort(dt.month)}';
  }

  static String fullDayLabel(DateTime dt, {DateTime? reference}) {
    final now = reference ?? DateTime.now();
    if (isSameDay(dt, now)) {
      return 'Hoy, ${dt.day} ${monthShort(dt.month)}';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (isSameDay(dt, yesterday)) {
      return 'Ayer, ${dt.day} ${monthShort(dt.month)}';
    }
    final wd = weekdayNamesShort[(dt.weekday - 1).clamp(0, 6)];
    return '$wd ${dt.day} ${monthShort(dt.month)}';
  }

  static String greetingForHour(int hour) {
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  static String dueDayLabel(int dueDay, int year, int month, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final maxDay = daysInMonth(year, month);
    final effectiveDay = dueDay.clamp(1, maxDay);
    final dueDate = DateTime(year, month, effectiveDay);
    final today = DateTime(ref.year, ref.month, ref.day);
    final diff = dueDate.difference(today).inDays;

    if (diff < 0) return 'Vencido hace ${diff.abs()} d';
    if (diff == 0) return 'Vence hoy';
    if (diff == 1) return 'Vence mañana';
    return 'En $diff días';
  }
}
