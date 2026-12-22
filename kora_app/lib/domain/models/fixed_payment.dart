class FixedPayment {
  const FixedPayment({
    required this.id,
    required this.name,
    required this.estimatedAmount,
    required this.dueDay,
    required this.categoryId,
    this.reminderDaysBefore = 2,
    this.active = true,
    this.createdAt = 0,
  });

  final String id;
  final String name;
  final int estimatedAmount;
  final int dueDay;
  final String categoryId;
  final int reminderDaysBefore;
  final bool active;
  final int createdAt;

  FixedPayment copyWith({
    String? id,
    String? name,
    int? estimatedAmount,
    int? dueDay,
    String? categoryId,
    int? reminderDaysBefore,
    bool? active,
    int? createdAt,
  }) {
    return FixedPayment(
      id: id ?? this.id,
      name: name ?? this.name,
      estimatedAmount: estimatedAmount ?? this.estimatedAmount,
      dueDay: dueDay ?? this.dueDay,
      categoryId: categoryId ?? this.categoryId,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'estimatedAmount': estimatedAmount,
        'dueDay': dueDay,
        'categoryId': categoryId,
        'reminderDaysBefore': reminderDaysBefore,
        'active': active,
        'createdAt': createdAt,
      };

  factory FixedPayment.fromMap(Map<String, dynamic> map, {String? id}) {
    return FixedPayment(
      id: id ?? (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      estimatedAmount: (map['estimatedAmount'] as num?)?.toInt() ?? 0,
      dueDay: (map['dueDay'] as num?)?.toInt() ?? 1,
      categoryId: map['categoryId'] as String? ?? 'servicios',
      reminderDaysBefore: (map['reminderDaysBefore'] as num?)?.toInt() ?? 2,
      active: map['active'] as bool? ?? true,
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class FixedPaymentStatus {
  const FixedPaymentStatus({
    required this.id,
    required this.fixedPaymentId,
    required this.year,
    required this.month,
    this.paid = false,
    this.actualAmount = 0,
    this.paidAt,
    this.paidBy,
    this.transactionId,
  });

  final String id;
  final String fixedPaymentId;
  final int year;
  final int month;
  final bool paid;
  final int actualAmount;
  final int? paidAt;
  final String? paidBy;
  final String? transactionId;

  static String buildId(int year, int month, String fixedPaymentId) =>
      '${year}_${month.toString().padLeft(2, '0')}_$fixedPaymentId';

  FixedPaymentStatus copyWith({
    String? id,
    String? fixedPaymentId,
    int? year,
    int? month,
    bool? paid,
    int? actualAmount,
    int? paidAt,
    String? paidBy,
    String? transactionId,
  }) {
    return FixedPaymentStatus(
      id: id ?? this.id,
      fixedPaymentId: fixedPaymentId ?? this.fixedPaymentId,
      year: year ?? this.year,
      month: month ?? this.month,
      paid: paid ?? this.paid,
      actualAmount: actualAmount ?? this.actualAmount,
      paidAt: paidAt ?? this.paidAt,
      paidBy: paidBy ?? this.paidBy,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'fixedPaymentId': fixedPaymentId,
        'year': year,
        'month': month,
        'paid': paid,
        'actualAmount': actualAmount,
        'paidAt': paidAt,
        'paidBy': paidBy,
        'transactionId': transactionId,
      };

  factory FixedPaymentStatus.fromMap(Map<String, dynamic> map, {String? id}) {
    return FixedPaymentStatus(
      id: id ?? (map['id'] as String? ?? ''),
      fixedPaymentId: map['fixedPaymentId'] as String? ?? '',
      year: (map['year'] as num?)?.toInt() ?? 2026,
      month: (map['month'] as num?)?.toInt() ?? 1,
      paid: map['paid'] as bool? ?? false,
      actualAmount: (map['actualAmount'] as num?)?.toInt() ?? 0,
      paidAt: (map['paidAt'] as num?)?.toInt(),
      paidBy: map['paidBy'] as String?,
      transactionId: map['transactionId'] as String?,
    );
  }
}
