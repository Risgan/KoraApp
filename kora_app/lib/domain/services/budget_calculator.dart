import '../../core/utils/date_utils.dart';
import '../models/models.dart';

class MonthlySummary {
  const MonthlySummary({
    required this.year,
    required this.month,
    required this.plannedIncome,
    required this.recordedIncome,
    required this.totalBudget,
    required this.totalExpenses,
    required this.totalFixedPaid,
    required this.totalOneTimePaid,
    required this.totalSavings,
    required this.spentByCategory,
    required this.spentByDay,
    required this.dailyAverage,
    required this.suggestedDailyBudget,
    required this.spentToday,
  });

  final int year;
  final int month;
  final int plannedIncome;
  final int recordedIncome;
  final int totalBudget;
  final int totalExpenses; // Variable + Fijos + 1 vez
  final int totalFixedPaid;
  final int totalOneTimePaid;
  final int totalSavings;
  final Map<String, int> spentByCategory;
  final Map<int, int> spentByDay; // 1..31 -> COP
  final int dailyAverage;
  final int suggestedDailyBudget;
  final int spentToday;

  int get effectiveIncome =>
      recordedIncome > 0 ? recordedIncome : plannedIncome;

  int get remainingMonthBudget => totalBudget - totalExpenses;

  double get executionRatio =>
      totalBudget <= 0 ? 0.0 : totalExpenses / totalBudget;

  int get netBalance => effectiveIncome - totalExpenses - totalSavings;
}

class MonthPoint {
  const MonthPoint({
    required this.month,
    required this.income,
    required this.expenses,
    required this.savings,
  });

  final int month;
  final int income;
  final int expenses;
  final int savings;
}

class AnnualSummary {
  const AnnualSummary({
    required this.year,
    required this.months,
    required this.totalPlannedBudget,
    required this.totalExecutedExpenses,
    required this.totalIncome,
    required this.totalSavings,
  });

  final int year;
  final List<MonthPoint> months;
  final int totalPlannedBudget;
  final int totalExecutedExpenses;
  final int totalIncome;
  final int totalSavings;

  double get executionRatio => totalPlannedBudget <= 0
      ? 0.0
      : totalExecutedExpenses / totalPlannedBudget;
}

abstract final class BudgetCalculator {
  static MonthlySummary calculateMonthly({
    required int year,
    required int month,
    required AnnualPlan? plan,
    required List<Transaction> transactions,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final monthTx =
        transactions.where((t) => t.year == year && t.month == month).toList();

    var recordedIncome = 0;
    var totalExpenses = 0;
    var totalFixedPaid = 0;
    var totalOneTimePaid = 0;
    var totalSavings = 0;
    var spentToday = 0;

    final spentByCategory = <String, int>{};
    final spentByDay = <int, int>{};

    for (final tx in monthTx) {
      if (tx.type == TransactionType.income) {
        recordedIncome += tx.amount;
      } else if (tx.type == TransactionType.savings) {
        totalSavings += tx.amount;
      } else {
        totalExpenses += tx.amount;
        if (tx.type == TransactionType.fixedPayment) {
          totalFixedPaid += tx.amount;
        } else if (tx.type == TransactionType.oneTimePurchase) {
          totalOneTimePaid += tx.amount;
        }
        spentByCategory[tx.categoryId] =
            (spentByCategory[tx.categoryId] ?? 0) + tx.amount;
        spentByDay[tx.day] = (spentByDay[tx.day] ?? 0) + tx.amount;

        if (tx.year == ref.year && tx.month == ref.month && tx.day == ref.day) {
          spentToday += tx.amount;
        }
      }
    }

    final totalBudget = plan?.totalMonthlyBudget ?? 0;
    final plannedIncome = plan?.estimatedMonthlyIncome ?? 0;

    final totalDays = KoraDateUtils.daysInMonth(year, month);
    final isCurrentMonth = year == ref.year && month == ref.month;
    final elapsedDays = isCurrentMonth ? ref.day.clamp(1, totalDays) : totalDays;
    final remainingDays =
        isCurrentMonth ? (totalDays - ref.day + 1).clamp(1, totalDays) : 1;

    final dailyAverage =
        elapsedDays > 0 ? (totalExpenses / elapsedDays).round() : 0;

    // Disponible diario sugerido considerando el presupuesto restante al inicio de hoy
    final remainingBeforeToday = totalBudget - (totalExpenses - spentToday);
    final suggestedDailyBudget = remainingBeforeToday <= 0
        ? 0
        : (remainingBeforeToday / remainingDays).round();

    return MonthlySummary(
      year: year,
      month: month,
      plannedIncome: plannedIncome,
      recordedIncome: recordedIncome,
      totalBudget: totalBudget,
      totalExpenses: totalExpenses,
      totalFixedPaid: totalFixedPaid,
      totalOneTimePaid: totalOneTimePaid,
      totalSavings: totalSavings,
      spentByCategory: spentByCategory,
      spentByDay: spentByDay,
      dailyAverage: dailyAverage,
      suggestedDailyBudget: suggestedDailyBudget,
      spentToday: spentToday,
    );
  }

  static AnnualSummary calculateAnnual({
    required int year,
    required AnnualPlan? plan,
    required List<Transaction> transactions,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final months = <MonthPoint>[];
    var totalIncome = 0;
    var totalExpenses = 0;
    var totalSavings = 0;

    for (var m = 1; m <= 12; m++) {
      final monthTx =
          transactions.where((t) => t.year == year && t.month == m);
      var inc = 0;
      var exp = 0;
      var sav = 0;
      for (final tx in monthTx) {
        if (tx.type == TransactionType.income) {
          inc += tx.amount;
        } else if (tx.type == TransactionType.savings) {
          sav += tx.amount;
        } else {
          exp += tx.amount;
        }
      }
      final includePlanned =
          year < ref.year || (year == ref.year && m <= ref.month);
      final effectiveInc = inc > 0
          ? inc
          : (includePlanned ? (plan?.estimatedMonthlyIncome ?? 0) : 0);
      months.add(
        MonthPoint(month: m, income: effectiveInc, expenses: exp, savings: sav),
      );
      totalIncome += effectiveInc;
      totalExpenses += exp;
      totalSavings += sav;
    }

    final totalPlannedBudget = (plan?.totalMonthlyBudget ?? 0) * 12;
    return AnnualSummary(
      year: year,
      months: months,
      totalPlannedBudget: totalPlannedBudget,
      totalExecutedExpenses: totalExpenses,
      totalIncome: totalIncome,
      totalSavings: totalSavings,
    );
  }

  /// Calcula la cuota mensual sugerida para cumplir una meta de ahorro antes de su fecha límite.
  static int? suggestedMonthlyQuota(SavingsGoal goal, {DateTime? now}) {
    if (goal.targetDateEpochMillis == null) return null;
    final remaining = goal.remainingAmount;
    if (remaining <= 0) return 0;

    final ref = now ?? DateTime.now();
    final target =
        DateTime.fromMillisecondsSinceEpoch(goal.targetDateEpochMillis!);
    var monthsLeft = (target.year - ref.year) * 12 + (target.month - ref.month);
    if (target.day > ref.day) {
      monthsLeft += 1;
    }
    final divisor = monthsLeft < 1 ? 1 : monthsLeft;
    return (remaining / divisor).ceil();
  }
}
