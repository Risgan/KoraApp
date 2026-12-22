abstract final class GoalType {
  static const travel = 'TRAVEL';
  static const vacation = 'VACATION';
  static const purchase = 'PURCHASE';
  static const emergency = 'EMERGENCY';
  static const other = 'OTHER';
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    this.iconName = 'savings',
    this.colorHex = 0xFF0F766E,
    required this.targetAmount,
    this.currentAmount = 0,
    this.targetDateEpochMillis,
    this.type = GoalType.other,
    this.active = true,
    this.createdAt = 0,
  });

  final String id;
  final String name;
  final String iconName;
  final int colorHex;
  final int targetAmount;
  final int currentAmount;
  final int? targetDateEpochMillis;
  final String type;
  final bool active;
  final int createdAt;

  double get progress =>
      targetAmount <= 0 ? 0.0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  int get remainingAmount =>
      (targetAmount - currentAmount).clamp(0, targetAmount);

  SavingsGoal copyWith({
    String? id,
    String? name,
    String? iconName,
    int? colorHex,
    int? targetAmount,
    int? currentAmount,
    int? targetDateEpochMillis,
    bool clearTargetDate = false,
    String? type,
    bool? active,
    int? createdAt,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDateEpochMillis: clearTargetDate
          ? null
          : (targetDateEpochMillis ?? this.targetDateEpochMillis),
      type: type ?? this.type,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconName': iconName,
        'colorHex': colorHex,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'targetDateEpochMillis': targetDateEpochMillis,
        'type': type,
        'active': active,
        'createdAt': createdAt,
      };

  factory SavingsGoal.fromMap(Map<String, dynamic> map, {String? id}) {
    return SavingsGoal(
      id: id ?? (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      iconName: map['iconName'] as String? ?? 'savings',
      colorHex: (map['colorHex'] as num?)?.toInt() ?? 0xFF0F766E,
      targetAmount: (map['targetAmount'] as num?)?.toInt() ?? 0,
      currentAmount: (map['currentAmount'] as num?)?.toInt() ?? 0,
      targetDateEpochMillis: (map['targetDateEpochMillis'] as num?)?.toInt(),
      type: map['type'] as String? ?? GoalType.other,
      active: map['active'] as bool? ?? true,
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class GoalContribution {
  const GoalContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.dateEpochMillis,
    required this.recordedBy,
    this.note = '',
    this.transactionId,
  });

  final String id;
  final String goalId;
  final int amount;
  final int dateEpochMillis;
  final String recordedBy;
  final String note;
  final String? transactionId;

  Map<String, dynamic> toMap() => {
        'id': id,
        'goalId': goalId,
        'amount': amount,
        'dateEpochMillis': dateEpochMillis,
        'recordedBy': recordedBy,
        'note': note,
        'transactionId': transactionId,
      };

  factory GoalContribution.fromMap(Map<String, dynamic> map, {String? id}) {
    return GoalContribution(
      id: id ?? (map['id'] as String? ?? ''),
      goalId: map['goalId'] as String? ?? '',
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      dateEpochMillis: (map['dateEpochMillis'] as num?)?.toInt() ?? 0,
      recordedBy: map['recordedBy'] as String? ?? '',
      note: map['note'] as String? ?? '',
      transactionId: map['transactionId'] as String?,
    );
  }
}
