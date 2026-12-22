import 'package:flutter_test/flutter_test.dart';
import 'package:kora_app/data/repositories/default_household_seed.dart';
import 'package:kora_app/domain/models/models.dart';
import 'package:kora_app/domain/parser/chat_expense_parser.dart';
import 'package:kora_app/domain/parser/parsed_chat_intent.dart';

void main() {
  const parser = ChatExpenseParser();
  late List<Category> categories;
  late List<FixedPayment> fixedPayments;
  late List<SavingsGoal> goals;
  final refDate = DateTime(2026, 4, 22, 12, 30);

  setUp(() {
    categories = DefaultHouseholdSeed.categories();
    fixedPayments = DefaultHouseholdSeed.fixedPayments();
    goals = DefaultHouseholdSeed.savingsGoals();
  });

  group('ChatExpenseParser - Montos en formato colombiano', () {
    test('interpreta "almuerzo 20mil" como gasto de 20.000 en Alimentación', () {
      final res = parser.parse(
        'almuerzo 20mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 20000);
      expect(exp.suggestedCategoryId, 'alimentacion');
      expect(exp.matchedKeyword, 'almuerzo');
      expect(exp.confidence, greaterThanOrEqualTo(0.9));
    });

    test('interpreta "uber 14.5k ayer" como gasto de 14.500 en Transporte de ayer', () {
      final res = parser.parse(
        'uber 14.5k ayer',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 14500);
      expect(exp.suggestedCategoryId, 'transporte');
      final dt = DateTime.fromMillisecondsSinceEpoch(exp.dateEpochMillis);
      expect(dt.year, 2026);
      expect(dt.month, 4);
      expect(dt.day, 21);
    });

    test('interpreta "mercado 185000" como gasto entero directo de 185.000', () {
      final res = parser.parse(
        'mercado 185000',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 185000);
      expect(exp.suggestedCategoryId, 'alimentacion');
    });

    test('interpreta "arriendo 1.2m" como pago fijo de 1.200.000', () {
      final res = parser.parse(
        'arriendo 1.2m',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<FixedPaymentIntent>());
      final fp = res as FixedPaymentIntent;
      expect(fp.amount, 1200000);
      expect(fp.fixedPaymentId, 'fp_arriendo');
      expect(fp.categoryId, 'vivienda');
    });

    test('interpreta "cafe 8.500" con separador de miles en Alimentación', () {
      final res = parser.parse(
        'cafe 8.500',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 8500);
      expect(exp.suggestedCategoryId, 'alimentacion');
    });

    test('interpreta "pague internet 90mil" como pago fijo de Servicios', () {
      final res = parser.parse(
        'pague internet 90mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<FixedPaymentIntent>());
      final fp = res as FixedPaymentIntent;
      expect(fp.amount, 90000);
      expect(fp.fixedPaymentId, 'fp_internet');
      expect(fp.categoryId, 'servicios');
    });

    test('interpreta "ahorro vacaciones 300mil" como aporte a meta', () {
      final res = parser.parse(
        'ahorro vacaciones 300mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<SavingsContributionIntent>());
      final sav = res as SavingsContributionIntent;
      expect(sav.amount, 300000);
      expect(sav.goalId, 'goal_vacaciones');
      expect(sav.goalName, 'Vacaciones Diciembre');
    });

    test('interpreta coma decimal y signo pesos: "\$20,5 mil" y "1,5 millones"', () {
      final res1 = parser.parse(
        'pizza \$20,5 mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res1, isA<ExpenseIntent>());
      expect(res1.amount, 20500);

      final res2 = parser.parse(
        'arriendo 1,5 millones',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res2, isA<FixedPaymentIntent>());
      expect(res2.amount, 1500000);
    });

    test('no confunde códigos alfanuméricos como "bmw320" con el monto', () {
      final res = parser.parse(
        'lavadero bmw320 50000',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 50000);
      expect(exp.suggestedCategoryId, 'transporte');
    });
  });

  group('ChatExpenseParser - Fechas relativas y explícitas', () {
    test('interpreta "hoy" manteniendo la fecha de referencia', () {
      final res = parser.parse(
        'almuerzo 18mil hoy',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      final dt = DateTime.fromMillisecondsSinceEpoch(res.dateEpochMillis);
      expect(dt.year, 2026);
      expect(dt.month, 4);
      expect(dt.day, 22);
    });

    test('interpreta "ayer" y "antier" incluso cruzando cambio de mes', () {
      final firstOfMay = DateTime(2026, 5, 1, 10, 0);

      final resAyer = parser.parse(
        'taxi 12k ayer',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: firstOfMay,
      );
      final dtAyer = DateTime.fromMillisecondsSinceEpoch(resAyer.dateEpochMillis);
      expect(dtAyer.month, 4);
      expect(dtAyer.day, 30);

      final resAntier = parser.parse(
        'antier farmacia 35mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: firstOfMay,
      );
      expect(resAntier, isA<ExpenseIntent>());
      final dtAntier =
          DateTime.fromMillisecondsSinceEpoch(resAntier.dateEpochMillis);
      expect(dtAntier.month, 4);
      expect(dtAntier.day, 29);
      expect((resAntier as ExpenseIntent).suggestedCategoryId, 'salud');
    });

    test('interpreta fecha explícita dd/MM sin confundirla con el monto', () {
      final res = parser.parse(
        'mercado 15/03 120mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      expect(res.amount, 120000);
      final dt = DateTime.fromMillisecondsSinceEpoch(res.dateEpochMillis);
      expect(dt.month, 3);
      expect(dt.day, 15);
    });
  });

  group('ChatExpenseParser - Tildes, mayúsculas, ingresos y casos borde', () {
    test('normaliza tildes y mayúsculas correctamente', () {
      final resCafe = parser.parse(
        'CAFÉ ÉXITO 18.500',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(resCafe, isA<ExpenseIntent>());
      expect(resCafe.amount, 18500);
      expect((resCafe as ExpenseIntent).suggestedCategoryId, 'alimentacion');

      final resLuz = parser.parse(
        'PAGUÉ ENERGÍA 145MIL',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(resLuz, isA<FixedPaymentIntent>());
      expect(resLuz.amount, 145000);
      expect((resLuz as FixedPaymentIntent).fixedPaymentId, 'fp_luz');

      final resAhorro = parser.parse(
        'AHORRÉ VACACIONES 250K',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(resAhorro, isA<SavingsContributionIntent>());
      expect(resAhorro.amount, 250000);
      expect((resAhorro as SavingsContributionIntent).goalId, 'goal_vacaciones');
    });

    test('maneja texto vacío, solo espacios o sin monto sin crashear', () {
      for (final input in [
        '',
        '   ',
        'almuerzo con Laura',
        'solo texto sin numeros',
        'almuerzo 0mil',
      ]) {
        final res = parser.parse(
          input,
          categories: categories,
          fixedPayments: fixedPayments,
          savingsGoals: goals,
          referenceDate: refDate,
        );
        expect(res, isA<UnrecognizedIntent>(), reason: 'Input: "$input"');
        expect(res.amount, 0);
      }
    });

    test('no confunde gastos normales con metas por palabras genéricas ("nueva", "sala")', () {
      final res = parser.parse(
        'ropa nueva 80mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 80000);
      expect(exp.suggestedCategoryId, 'hogar');
    });

    test('detecta ingresos con palabras clave de salario o quincena', () {
      final res = parser.parse(
        'quincena 3.4m',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(res, isA<IncomeIntent>());
      expect(res.amount, 3400000);
    });
  });

  group('ChatExpenseParser - Aprendizaje de palabras clave', () {
    test('aprende una palabra nueva al agregarla al diccionario de una categoría', () {
      // Antes de aprender: "crepes 45mil" no existe en keywords y cae en "otros"
      final before = parser.parse(
        'crepes 45mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(before, isA<ExpenseIntent>());
      final beforeExp = before as ExpenseIntent;
      expect(beforeExp.suggestedCategoryId, 'otros');
      expect(beforeExp.learnableKeyword, 'crepes');
      expect(beforeExp.confidence, lessThan(0.5));

      // Simulamos que el usuario corrige la categoría a "alimentacion" y se aprende "crepes"
      final updatedCategories = categories.map((cat) {
        if (cat.id == 'alimentacion') {
          return cat.copyWith(
            keywords: [...cat.keywords, beforeExp.learnableKeyword!],
          );
        }
        return cat;
      }).toList();

      // Después de aprender: "crepes 45mil" se clasifica automáticamente en "alimentacion"
      final after = parser.parse(
        'crepes 45mil',
        categories: updatedCategories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: refDate,
      );
      expect(after, isA<ExpenseIntent>());
      final afterExp = after as ExpenseIntent;
      expect(afterExp.suggestedCategoryId, 'alimentacion');
      expect(afterExp.matchedKeyword, 'crepes');
      expect(afterExp.confidence, 0.95);
    });
  });
}
