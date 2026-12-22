import 'package:flutter_test/flutter_test.dart';
import 'package:kora_app/domain/services/colombian_holidays.dart';

void main() {
  group('ColombianHolidays - Año 2026', () {
    final holidays2026 = ColombianHolidays.forYear(2026);
    final map2026 = ColombianHolidays.mapForYear(2026);

    test('retorna exactamente 18 festivos oficiales ordenados cronológicamente', () {
      expect(holidays2026.length, 18);
      expect(map2026.length, 18);
      for (var i = 1; i < holidays2026.length; i++) {
        expect(
          holidays2026[i].date.isAfter(holidays2026[i - 1].date),
          isTrue,
          reason: 'Festivos deben estar ordenados ascendentemente',
        );
      }
    });

    test('verifica fechas exactas oficiales de Colombia en 2026', () {
      expect(map2026[DateTime(2026, 1, 1)]?.name, 'Año Nuevo');
      expect(map2026[DateTime(2026, 1, 12)]?.name, 'Día de los Reyes Magos');
      expect(DateTime(2026, 1, 12).weekday, DateTime.monday);

      expect(map2026[DateTime(2026, 3, 23)]?.name, 'Día de San José');
      expect(map2026[DateTime(2026, 4, 2)]?.name, 'Jueves Santo');
      expect(map2026[DateTime(2026, 4, 3)]?.name, 'Viernes Santo');

      expect(map2026[DateTime(2026, 5, 1)]?.name, 'Día del Trabajo');
      expect(map2026[DateTime(2026, 5, 18)]?.name, 'Ascensión del Señor');
      expect(DateTime(2026, 5, 18).weekday, DateTime.monday);

      expect(map2026[DateTime(2026, 6, 8)]?.name, 'Corpus Christi');
      expect(DateTime(2026, 6, 8).weekday, DateTime.monday);

      expect(map2026[DateTime(2026, 6, 15)]?.name, 'Sagrado Corazón de Jesús');
      expect(DateTime(2026, 6, 15).weekday, DateTime.monday);

      expect(map2026[DateTime(2026, 6, 29)]?.name, 'San Pedro y San Pablo');
      expect(map2026[DateTime(2026, 7, 20)]?.name, 'Día de la Independencia');
      expect(DateTime(2026, 7, 20).weekday, DateTime.monday);

      expect(map2026[DateTime(2026, 8, 7)]?.name, 'Batalla de Boyacá');
      expect(map2026[DateTime(2026, 8, 17)]?.name, 'Asunción de la Virgen');
      expect(map2026[DateTime(2026, 10, 12)]?.name, 'Día de la Raza');
      expect(map2026[DateTime(2026, 11, 2)]?.name, 'Todos los Santos');
      expect(
        map2026[DateTime(2026, 11, 16)]?.name,
        'Independencia de Cartagena',
      );
      expect(map2026[DateTime(2026, 12, 8)]?.name, 'Inmaculada Concepción');
      expect(map2026[DateTime(2026, 12, 25)]?.name, 'Navidad');
    });

    test('todos los festivos marcados como puente (isBridgeMonday) caen en lunes', () {
      final bridges = holidays2026.where((h) => h.isBridgeMonday).toList();
      expect(bridges, isNotEmpty);
      for (final h in bridges) {
        expect(
          h.date.weekday,
          DateTime.monday,
          reason: '${h.name} (${h.date}) debe caer en lunes',
        );
      }
    });

    test('todos los festivos trasladados por Ley Emiliani y móviles de lunes caen en lunes', () {
      const emilianiNames = {
        'Día de los Reyes Magos',
        'Día de San José',
        'San Pedro y San Pablo',
        'Asunción de la Virgen',
        'Día de la Raza',
        'Todos los Santos',
        'Independencia de Cartagena',
        'Ascensión del Señor',
        'Corpus Christi',
        'Sagrado Corazón de Jesús',
      };

      for (final name in emilianiNames) {
        final match = holidays2026.firstWhere((h) => h.name == name);
        expect(match.date.weekday, DateTime.monday, reason: name);
        expect(match.isBridgeMonday, isTrue, reason: name);
      }
    });

    test('forMonth filtra correctamente los festivos por mes', () {
      // Febrero y Septiembre no tienen festivos en Colombia en 2026
      expect(ColombianHolidays.forMonth(2026, 2), isEmpty);
      expect(ColombianHolidays.forMonth(2026, 9), isEmpty);

      // Junio 2026 tiene 3 festivos: Corpus Christi (8), Sagrado Corazón (15), San Pedro y San Pablo (29)
      final june = ColombianHolidays.forMonth(2026, 6);
      expect(june.length, 3);
      expect(june.map((h) => h.date.day).toList(), [8, 15, 29]);

      // Abril 2026 tiene 2 festivos: Jueves Santo (2) y Viernes Santo (3)
      final april = ColombianHolidays.forMonth(2026, 4);
      expect(april.length, 2);
      expect(april.map((h) => h.date.day).toList(), [2, 3]);
    });
  });

  group('ColombianHolidays - Año 2027', () {
    final holidays2027 = ColombianHolidays.forYear(2027);
    final map2027 = ColombianHolidays.mapForYear(2027);

    test('retorna exactamente 18 festivos oficiales en 2027', () {
      expect(holidays2027.length, 18);
      expect(map2027.length, 18);
    });

    test('verifica Pascua 2027 (28 marzo), Semana Santa y Reyes Magos', () {
      expect(map2027[DateTime(2027, 1, 11)]?.name, 'Día de los Reyes Magos');
      expect(DateTime(2027, 1, 11).weekday, DateTime.monday);

      expect(map2027[DateTime(2027, 3, 25)]?.name, 'Jueves Santo');
      expect(map2027[DateTime(2027, 3, 26)]?.name, 'Viernes Santo');

      // Móviles desde Pascua 2027-03-28
      expect(map2027[DateTime(2027, 5, 10)]?.name, 'Ascensión del Señor');
      expect(DateTime(2027, 5, 10).weekday, DateTime.monday);

      expect(map2027[DateTime(2027, 5, 31)]?.name, 'Corpus Christi');
      expect(DateTime(2027, 5, 31).weekday, DateTime.monday);

      expect(map2027[DateTime(2027, 6, 7)]?.name, 'Sagrado Corazón de Jesús');
      expect(DateTime(2027, 6, 7).weekday, DateTime.monday);
    });

    test('todos los festivos trasladados por Ley Emiliani en 2027 caen en lunes', () {
      const emilianiNames = {
        'Día de los Reyes Magos',
        'Día de San José',
        'San Pedro y San Pablo',
        'Asunción de la Virgen',
        'Día de la Raza',
        'Todos los Santos',
        'Independencia de Cartagena',
      };

      for (final name in emilianiNames) {
        final match = holidays2027.firstWhere((h) => h.name == name);
        expect(match.date.weekday, DateTime.monday, reason: name);
        expect(match.isBridgeMonday, isTrue, reason: name);
      }
    });
  });
}
