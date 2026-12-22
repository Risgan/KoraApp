class AnnualPlan {
  const AnnualPlan({
    required this.year,
    this.estimatedMonthlyIncome = 0,
    this.categoryBudgets = const {},
    this.updatedAt = 0,
  });

  final int year;
  final int estimatedMonthlyIncome;
  final Map<String, int> categoryBudgets;
  final int updatedAt;

  int get totalMonthlyBudget =>
      categoryBudgets.values.fold<int>(0, (sum, v) => sum + v);

  AnnualPlan copyWith({
    int? year,
    int? estimatedMonthlyIncome,
    Map<String, int>? categoryBudgets,
    int? updatedAt,
  }) {
    return AnnualPlan(
      year: year ?? this.year,
      estimatedMonthlyIncome:
          estimatedMonthlyIncome ?? this.estimatedMonthlyIncome,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'year': year,
        'estimatedMonthlyIncome': estimatedMonthlyIncome,
        'categoryBudgets': categoryBudgets,
        'updatedAt': updatedAt,
      };

  factory AnnualPlan.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawBudgets =
        Map<String, dynamic>.from(map['categoryBudgets'] ?? const {});
    return AnnualPlan(
      year: (map['year'] as num?)?.toInt() ?? int.tryParse(id ?? '') ?? 2026,
      estimatedMonthlyIncome:
          (map['estimatedMonthlyIncome'] as num?)?.toInt() ?? 0,
      categoryBudgets:
          rawBudgets.map((k, v) => MapEntry(k, (v as num).toInt())),
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }
}
