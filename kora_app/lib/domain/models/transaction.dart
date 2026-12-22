abstract final class TransactionType {
  static const expense = 'EXPENSE';
  static const income = 'INCOME';
  static const fixedPayment = 'FIXED_PAYMENT';
  static const oneTimePurchase = 'ONE_TIME_PURCHASE';
  static const savings = 'SAVINGS';

  static String label(String type) {
    return switch (type) {
      income => 'Ingreso',
      fixedPayment => 'Pago Fijo',
      oneTimePurchase => 'Compra 1 Vez',
      savings => 'Ahorro',
      _ => 'Gasto',
    };
  }
}

class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.description,
    required this.dateEpochMillis,
    required this.year,
    required this.month,
    required this.day,
    required this.recordedBy,
    this.originalChatText,
    this.referenceId,
    this.createdAt = 0,
  });

  final String id;
  final String type;
  final int amount;
  final String categoryId;
  final String description;
  final int dateEpochMillis;
  final int year;
  final int month;
  final int day;
  final String recordedBy;
  final String? originalChatText;
  final String? referenceId;
  final int createdAt;

  bool get isOutflow =>
      type == TransactionType.expense ||
      type == TransactionType.fixedPayment ||
      type == TransactionType.oneTimePurchase;

  Transaction copyWith({
    String? id,
    String? type,
    int? amount,
    String? categoryId,
    String? description,
    int? dateEpochMillis,
    int? year,
    int? month,
    int? day,
    String? recordedBy,
    String? originalChatText,
    String? referenceId,
    int? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      dateEpochMillis: dateEpochMillis ?? this.dateEpochMillis,
      year: year ?? this.year,
      month: month ?? this.month,
      day: day ?? this.day,
      recordedBy: recordedBy ?? this.recordedBy,
      originalChatText: originalChatText ?? this.originalChatText,
      referenceId: referenceId ?? this.referenceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'amount': amount,
        'categoryId': categoryId,
        'description': description,
        'dateEpochMillis': dateEpochMillis,
        'year': year,
        'month': month,
        'day': day,
        'recordedBy': recordedBy,
        'originalChatText': originalChatText,
        'referenceId': referenceId,
        'createdAt': createdAt,
      };

  factory Transaction.fromMap(Map<String, dynamic> map, {String? id}) {
    return Transaction(
      id: id ?? (map['id'] as String? ?? ''),
      type: map['type'] as String? ?? TransactionType.expense,
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      categoryId: map['categoryId'] as String? ?? 'otros',
      description: map['description'] as String? ?? '',
      dateEpochMillis: (map['dateEpochMillis'] as num?)?.toInt() ?? 0,
      year: (map['year'] as num?)?.toInt() ?? 2026,
      month: (map['month'] as num?)?.toInt() ?? 1,
      day: (map['day'] as num?)?.toInt() ?? 1,
      recordedBy: map['recordedBy'] as String? ?? '',
      originalChatText: map['originalChatText'] as String?,
      referenceId: map['referenceId'] as String?,
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}
