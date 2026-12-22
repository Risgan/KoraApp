import 'package:flutter_test/flutter_test.dart';
import 'package:kora_app/data/repositories/default_household_seed.dart';
import 'package:kora_app/domain/parser/chat_expense_parser.dart';
import 'package:kora_app/domain/parser/parsed_chat_intent.dart';
import 'package:kora_app/domain/services/budget_calculator.dart';

void main() {
  const parser = ChatExpenseParser();
  final categories = DefaultHouseholdSeed.categories();
  final fixedPayments = DefaultHouseholdSeed.fixedPayments();
  final goals = DefaultHouseholdSeed.savingsGoals();

  group('ChatExpenseParser', () {
    test('interpreta "almuerzo 20mil" como gasto en Alimentación', () {
      final res = parser.parse(
        'almuerzo 20mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 20000);
      expect(exp.suggestedCategoryId, 'alimentacion');
    });

    test('interpreta "uber 14.5k ayer" como gasto en Transporte de ayer', () {
      final ref = DateTime(2026, 4, 22, 12);
      final res = parser.parse(
        'uber 14.5k ayer',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
        referenceDate: ref,
      );
      expect(res, isA<ExpenseIntent>());
      final exp = res as ExpenseIntent;
      expect(exp.amount, 14500);
      expect(exp.suggestedCategoryId, 'transporte');
      final dt = DateTime.fromMillisecondsSinceEpoch(exp.dateEpochMillis);
      expect(dt.day, 21);
    });

    test('interpreta "pague internet 90mil" como pago fijo', () {
      final res = parser.parse(
        'pague internet 90mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
      );
      expect(res, isA<FixedPaymentIntent>());
      final fp = res as FixedPaymentIntent;
      expect(fp.amount, 90000);
      expect(fp.fixedPaymentId, 'fp_internet');
    });

    test('interpreta "ahorro vacaciones 300mil" como aporte a meta', () {
      final res = parser.parse(
        'ahorro vacaciones 300mil',
        categories: categories,
        fixedPayments: fixedPayments,
        savingsGoals: goals,
      );
      expect(res, isA<SavingsContributionIntent>());
      final sav = res as SavingsContributionIntent;
      expect(sav.amount, 300000);
      expect(sav.goalId, 'goal_vacaciones');
    });
  });

  group('BudgetCalculator', () {
    test('calcula cuota mensual sugerida de meta', () {
      final goal = goals.first; // 2.8M de 5M, faltan 2.2M
      final quota = BudgetCalculator.suggestedMonthlyQuota(
        goal,
        now: DateTime(DateTime.now().year, 10, 15),
      );
      expect(quota, isNotNull);
      expect(quota!, greaterThan(0));
    });
  });
}
