sealed class ParsedChatIntent {
  const ParsedChatIntent({
    required this.rawText,
    required this.amount,
    required this.dateEpochMillis,
    required this.description,
    this.learnableKeyword,
  });

  final String rawText;
  final int amount;
  final int dateEpochMillis;
  final String description;
  final String? learnableKeyword;
}

final class ExpenseIntent extends ParsedChatIntent {
  const ExpenseIntent({
    required super.rawText,
    required super.amount,
    required super.dateEpochMillis,
    required super.description,
    required this.suggestedCategoryId,
    this.matchedKeyword,
    required this.confidence,
    super.learnableKeyword,
  });

  final String suggestedCategoryId;
  final String? matchedKeyword;
  final double confidence;
}

final class FixedPaymentIntent extends ParsedChatIntent {
  const FixedPaymentIntent({
    required super.rawText,
    required super.amount,
    required super.dateEpochMillis,
    required super.description,
    required this.fixedPaymentId,
    required this.fixedPaymentName,
    required this.categoryId,
  });

  final String fixedPaymentId;
  final String fixedPaymentName;
  final String categoryId;
}

final class SavingsContributionIntent extends ParsedChatIntent {
  const SavingsContributionIntent({
    required super.rawText,
    required super.amount,
    required super.dateEpochMillis,
    required super.description,
    this.goalId,
    this.goalName,
  });

  final String? goalId;
  final String? goalName;
}

final class IncomeIntent extends ParsedChatIntent {
  const IncomeIntent({
    required super.rawText,
    required super.amount,
    required super.dateEpochMillis,
    required super.description,
  });
}

final class UnrecognizedIntent extends ParsedChatIntent {
  const UnrecognizedIntent({
    required super.rawText,
    required this.reason,
  }) : super(amount: 0, dateEpochMillis: 0, description: rawText);

  final String reason;
}
