import 'package:flutter_test/flutter_test.dart';
import 'package:kora_app/data/repositories/default_household_seed.dart';
import 'package:kora_app/domain/models/models.dart';
import 'package:kora_app/domain/services/csv_exporter.dart';

void main() {
  final categories = DefaultHouseholdSeed.categories();

  group('CsvExporter.buildCsv', () {
    test('incluye BOM UTF-8 y encabezados esperados incluso sin transacciones', () {
      final csv = CsvExporter.buildCsv(
        transactions: const [],
        categories: categories,
      );

      expect(csv.startsWith('\uFEFF'), isTrue);
      final lines = csv.substring(1).trim().split('\n');
      expect(lines.length, 1);
      expect(
        lines.first,
        'Fecha,Año,Mes,Tipo,Categoría,Descripción,Monto COP,Registrado Por,Texto Original Chat',
      );
    });

    test('formatea filas, signos de montos, miembros y orden descendente por fecha', () {
      final txOlder = Transaction(
        id: 't1',
        type: TransactionType.expense,
        amount: 25000,
        categoryId: 'alimentacion',
        description: 'Almuerzo ejecutivo',
        dateEpochMillis: DateTime(2026, 4, 10, 13).millisecondsSinceEpoch,
        year: 2026,
        month: 4,
        day: 10,
        recordedBy: MemberProfile.lauraCelemin.id,
        originalChatText: 'almuerzo 25mil',
      );

      final txNewer = Transaction(
        id: 't2',
        type: TransactionType.income,
        amount: 3400000,
        categoryId: 'otros',
        description: 'Quincena',
        dateEpochMillis: DateTime(2026, 4, 15, 9).millisecondsSinceEpoch,
        year: 2026,
        month: 4,
        day: 15,
        recordedBy: MemberProfile.johnRueda.id,
        originalChatText: 'quincena 3.4m',
      );

      final csv = CsvExporter.buildCsv(
        transactions: [txOlder, txNewer],
        categories: categories,
      );

      final lines = csv.substring(1).trim().split('\n');
      expect(lines.length, 3);
      // Más reciente primero (ingreso positivo)
      expect(
        lines[1],
        '2026-04-15,2026,4,Ingreso,Otros,Quincena,3400000,John Rueda,quincena 3.4m',
      );
      // Más antiguo después (gasto negativo)
      expect(
        lines[2],
        '2026-04-10,2026,4,Gasto,Alimentación,Almuerzo ejecutivo,-25000,Laura Celemín,almuerzo 25mil',
      );
    });

    test('escapa correctamente comas, comillas dobles y saltos de línea', () {
      final txSpecial = Transaction(
        id: 't3',
        type: TransactionType.expense,
        amount: 42000,
        categoryId: 'alimentacion',
        description: 'Café "Juan Valdez", pan y torta',
        dateEpochMillis: DateTime(2026, 4, 20, 16).millisecondsSinceEpoch,
        year: 2026,
        month: 4,
        day: 20,
        recordedBy: MemberProfile.johnRueda.id,
        originalChatText: 'cafe "jv", pan\n42mil',
      );

      final csv = CsvExporter.buildCsv(
        transactions: [txSpecial],
        categories: categories,
      );

      expect(csv, contains('"Café ""Juan Valdez"", pan y torta"'));
      expect(csv, contains('"cafe ""jv"", pan\n42mil"'));
    });
  });
}
