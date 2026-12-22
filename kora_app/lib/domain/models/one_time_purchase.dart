abstract final class PurchaseStatus {
  static const pending = 'PENDING';
  static const executed = 'EXECUTED';
}

class OneTimePurchase {
  const OneTimePurchase({
    required this.id,
    required this.year,
    required this.month,
    required this.name,
    required this.estimatedAmount,
    this.actualAmount,
    this.status = PurchaseStatus.pending,
    required this.categoryId,
    this.executedAt,
    this.executedBy,
    this.transactionId,
    this.notes = '',
  });

  final String id;
  final int year;
  final int month;
  final String name;
  final int estimatedAmount;
  final int? actualAmount;
  final String status;
  final String categoryId;
  final int? executedAt;
  final String? executedBy;
  final String? transactionId;
  final String notes;

  bool get isExecuted => status == PurchaseStatus.executed;

  OneTimePurchase copyWith({
    String? id,
    int? year,
    int? month,
    String? name,
    int? estimatedAmount,
    int? actualAmount,
    String? status,
    String? categoryId,
    int? executedAt,
    String? executedBy,
    String? transactionId,
    String? notes,
  }) {
    return OneTimePurchase(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      name: name ?? this.name,
      estimatedAmount: estimatedAmount ?? this.estimatedAmount,
      actualAmount: actualAmount ?? this.actualAmount,
      status: status ?? this.status,
      categoryId: categoryId ?? this.categoryId,
      executedAt: executedAt ?? this.executedAt,
      executedBy: executedBy ?? this.executedBy,
      transactionId: transactionId ?? this.transactionId,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'year': year,
        'month': month,
        'name': name,
        'estimatedAmount': estimatedAmount,
        'actualAmount': actualAmount,
        'status': status,
        'categoryId': categoryId,
        'executedAt': executedAt,
        'executedBy': executedBy,
        'transactionId': transactionId,
        'notes': notes,
      };

  factory OneTimePurchase.fromMap(Map<String, dynamic> map, {String? id}) {
    return OneTimePurchase(
      id: id ?? (map['id'] as String? ?? ''),
      year: (map['year'] as num?)?.toInt() ?? 2026,
      month: (map['month'] as num?)?.toInt() ?? 1,
      name: map['name'] as String? ?? '',
      estimatedAmount: (map['estimatedAmount'] as num?)?.toInt() ?? 0,
      actualAmount: (map['actualAmount'] as num?)?.toInt(),
      status: map['status'] as String? ?? PurchaseStatus.pending,
      categoryId: map['categoryId'] as String? ?? 'otros',
      executedAt: (map['executedAt'] as num?)?.toInt(),
      executedBy: map['executedBy'] as String?,
      transactionId: map['transactionId'] as String?,
      notes: map['notes'] as String? ?? '',
    );
  }
}
