import 'package:flutter_test/flutter_test.dart';
import 'package:kora_app/domain/models/models.dart';
import 'package:kora_app/domain/services/budget_calculator.dart';

Transaction _tx({
  required String id,
  required String type,
  required int amount,
  required int year,
  required int month,
  required int day,
  String categoryId = 'alimentacion',
}) {
  final dt = DateTime(year, month, day, 12);
  return Transaction(
    id: id,
    type: type,
    amount: amount,
    categoryId: categoryId,
    description: 'Tx $id',
    dateEpochMillis: dt.millisecondsSinceEpoch,
    year: year,
    month: month,
    day: day,
    recordedBy: MemberProfile.johnRueda.id,
  );
}

void main() {
  const samplePlan = AnnualPlan(
    year: 2026,
    estimatedMonthlyIncome: 6000000,
    categoryBudgets: {
      'vivienda': 1500000,
      'alimentacion': 1000000,
      'transporte': 500000,
    },
  ); // totalMonthlyBudget = 3.000.000

  group('BudgetCalculator.calculateMonthly', () {
    test('calcula presupuestado vs ejecutado, saldos y desglose por tipo/categoría', () {
      final now = DateTime(2026, 4, 10, 14);
      final txs = [
        _tx(
          id: '1',
          type: TransactionType.fixedPayment,
          amount: 1500000,
          year: 2026,
          month: 4,
          day: 5,
          categoryId: 'vivienda',
        ),
        _tx(
          id: '2',
          type: TransactionType.expense,
          amount: 300000,
          year: 2026,
          month: 4,
          day: 8,
          categoryId: 'alimentacion',
        ),
        _tx(
          id: '3',
          type: TransactionType.oneTimePurchase,
          amount: 100000,
          year: 2026,
          month: 4,
          day: 10,
          categoryId: 'transporte',
        ),
        _tx(
          id: '4',
          type: TransactionType.savings,
          amount: 400000,
          year: 2026,
          month: 4,
          day: 6,
          categoryId: 'otros',
        ),
        // Transacción de otro mes: no debe contaminar abril
        _tx(
          id: '5',
          type: TransactionType.expense,
          amount: 999999,
          year: 2026,
          month: 3,
          day: 15,
          categoryId: 'alimentacion',
        ),
      ];

      final summary = BudgetCalculator.calculateMonthly(
        year: 2026,
        month: 4,
        plan: samplePlan,
        transactions: txs,
        now: now,
      );

      expect(summary.totalBudget, 3000000);
      expect(summary.totalExpenses, 1900000);
      expect(summary.totalFixedPaid, 1500000);
      expect(summary.totalOneTimePaid, 100000);
      expect(summary.totalSavings, 400000);
      expect(summary.spentToday, 100000);
      expect(summary.remainingMonthBudget, 1100000);
      expect(summary.executionRatio, closeTo(1900000 / 3000000, 0.0001));
      expect(summary.effectiveIncome, 6000000);
      expect(summary.netBalance, 6000000 - 1900000 - 400000);
      expect(summary.spentByCategory['vivienda'], 1500000);
      expect(summary.spentByCategory['alimentacion'], 300000);
      expect(summary.spentByCategory['transporte'], 100000);
      expect(summary.spentByDay[10], 100000);

      // Abril tiene 30 días. Día 10 => quedan 21 días (10..30 inclusive).
      // Restante antes de hoy = 3.000.000 - (1.900.000 - 100.000) = 1.200.000
      // Sugerido diario = round(1.200.000 / 21) = 57143
      expect(summary.suggestedDailyBudget, (1200000 / 21).round());
    });

    test('calcula disponible diario en el último día del mes', () {
      final lastDay = DateTime(2026, 4, 30, 18); // Abril tiene 30 días
      final txs = [
        _tx(
          id: '1',
          type: TransactionType.expense,
          amount: 2700000,
          year: 2026,
          month: 4,
          day: 20,
        ),
        _tx(
          id: '2',
          type: TransactionType.expense,
          amount: 50000,
          year: 2026,
          month: 4,
          day: 30,
        ),
      ];

      final summary = BudgetCalculator.calculateMonthly(
        year: 2026,
        month: 4,
        plan: samplePlan,
        transactions: txs,
        now: lastDay,
      );

      // Restante al inicio del último día: 3.000.000 - 2.700.000 = 300.000, queda 1 día
      expect(summary.suggestedDailyBudget, 300000);
      expect(summary.spentToday, 50000);
      expect(summary.remainingMonthBudget, 250000);
    });

    test('devuelve disponible diario 0 cuando el presupuesto ya se excedió antes de hoy', () {
      final now = DateTime(2026, 4, 25, 11);
      final txs = [
        _tx(
          id: '1',
          type: TransactionType.expense,
          amount: 3200000,
          year: 2026,
          month: 4,
          day: 15,
        ),
      ];

      final summary = BudgetCalculator.calculateMonthly(
        year: 2026,
        month: 4,
        plan: samplePlan,
        transactions: txs,
        now: now,
      );

      expect(summary.remainingMonthBudget, -200000);
      expect(summary.executionRatio, greaterThan(1.0));
      expect(summary.suggestedDailyBudget, 0);
    });

    test('maneja plan nulo sin división por cero', () {
      final summary = BudgetCalculator.calculateMonthly(
        year: 2026,
        month: 4,
        plan: null,
        transactions: const [],
        now: DateTime(2026, 4, 15),
      );
      expect(summary.totalBudget, 0);
      expect(summary.executionRatio, 0.0);
      expect(summary.suggestedDailyBudget, 0);
    });
  });

  group('BudgetCalculator.suggestedMonthlyQuota', () {
    test('calcula cuota mensual sugerida con fecha futura exacta', () {
      final goal = SavingsGoal(
        id: 'g1',
        name: 'Vacaciones',
        targetAmount: 5000000,
        currentAmount: 2000000, // faltan 3.000.000
        targetDateEpochMillis: DateTime(2026, 10, 15).millisecondsSinceEpoch,
      );

      final quota = BudgetCalculator.suggestedMonthlyQuota(
        goal,
        now: DateTime(2026, 4, 15), // 6 meses exactos
      );
      expect(quota, 500000);
    });

    test('redondea hacia arriba cuando hay días adicionales y división inexacta', () {
      final goal = SavingsGoal(
        id: 'g2',
        name: 'TV',
        targetAmount: 1000000,
        currentAmount: 0,
        targetDateEpochMillis: DateTime(2026, 6, 20).millisecondsSinceEpoch,
      );

      // De abril 10 a junio 20 => 2 meses + 1 (porque 20 > 10) = 3 meses
      final quota = BudgetCalculator.suggestedMonthlyQuota(
        goal,
        now: DateTime(2026, 4, 10),
      );
      expect(quota, (1000000 / 3).ceil());
    });

    test('devuelve 0 cuando la meta ya está completada', () {
      final goal = SavingsGoal(
        id: 'g3',
        name: 'Fondo completo',
        targetAmount: 2000000,
        currentAmount: 2500000,
        targetDateEpochMillis: DateTime(2026, 12, 15).millisecondsSinceEpoch,
      );

      final quota = BudgetCalculator.suggestedMonthlyQuota(
        goal,
        now: DateTime(2026, 4, 15),
      );
      expect(quota, 0);
    });

    test('devuelve null cuando la meta no tiene fecha objetivo', () {
      const goal = SavingsGoal(
        id: 'g4',
        name: 'Sin fecha',
        targetAmount: 4000000,
        currentAmount: 1000000,
        targetDateEpochMillis: null,
      );

      final quota = BudgetCalculator.suggestedMonthlyQuota(
        goal,
        now: DateTime(2026, 4, 15),
      );
      expect(quota, isNull);
    });

    test('devuelve el total restante si la fecha objetivo ya venció', () {
      final goal = SavingsGoal(
        id: 'g5',
        name: 'Vencida',
        targetAmount: 1500000,
        currentAmount: 500000,
        targetDateEpochMillis: DateTime(2026, 3, 1).millisecondsSinceEpoch,
      );

      final quota = BudgetCalculator.suggestedMonthlyQuota(
        goal,
        now: DateTime(2026, 4, 15),
      );
      expect(quota, 1000000);
    });
  });

  group('BudgetCalculator.calculateAnnual', () {
    test('construye comparativa anual de 12 meses con ingresos, gastos y ahorros', () {
      final txs = [
        _tx(
          id: 'a1',
          type: TransactionType.income,
          amount: 7000000,
          year: 2026,
          month: 1,
          day: 15,
        ),
        _tx(
          id: 'a2',
          type: TransactionType.expense,
          amount: 2500000,
          year: 2026,
          month: 1,
          day: 20,
        ),
        _tx(
          id: 'a3',
          type: TransactionType.fixedPayment,
          amount: 1500000,
          year: 2026,
          month: 2,
          day: 5,
        ),
        _tx(
          id: 'a4',
          type: TransactionType.savings,
          amount: 500000,
          year: 2026,
          month: 3,
          day: 10,
        ),
      ];

      final annual = BudgetCalculator.calculateAnnual(
        year: 2026,
        plan: samplePlan,
        transactions: txs,
        now: DateTime(2026, 4, 22),
      );

      expect(annual.months.length, 12);
      expect(annual.totalPlannedBudget, 3000000 * 12);
      expect(annual.totalExecutedExpenses, 4000000);
      expect(annual.totalSavings, 500000);
      expect(annual.executionRatio, closeTo(4000000 / 36000000, 0.0001));

      // Mes 1 tiene ingreso real 7M; meses 2, 3, 4 usan estimado 6M; meses 5..12 son futuros (0)
      expect(annual.months[0].income, 7000000);
      expect(annual.months[0].expenses, 2500000);
      expect(annual.months[1].income, 6000000);
      expect(annual.months[1].expenses, 1500000);
      expect(annual.months[2].savings, 500000);
      expect(annual.months[3].income, 6000000);
      expect(annual.months[4].income, 0);
      expect(annual.totalIncome, 7000000 + 6000000 * 3);
    });

    test('incluye ingresos estimados en los 12 meses al consultar un año pasado', () {
      final annualPast = BudgetCalculator.calculateAnnual(
        year: 2025,
        plan: samplePlan.copyWith(year: 2025),
        transactions: const [],
        now: DateTime(2026, 4, 22),
      );

      expect(annualPast.months.length, 12);
      expect(annualPast.totalIncome, 6000000 * 12);
    });
  });
}
