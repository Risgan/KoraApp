import '../models/models.dart';
import 'amount_extractor.dart';
import 'date_extractor.dart';
import 'parsed_chat_intent.dart';
import 'text_normalizer.dart';

class ChatExpenseParser {
  const ChatExpenseParser();

  static const Set<String> _savingsTriggers = {
    'ahorro',
    'ahorre',
    'ahorrar',
    'meta',
    'aporte',
    'aportar',
    'alcancia',
  };

  static const Set<String> _fixedTriggers = {
    'pague',
    'pago',
    'pagar',
    'factura',
    'recibo',
    'cuota',
  };

  static const Set<String> _incomeTriggers = {
    'ingreso',
    'salario',
    'nomina',
    'quincena',
    'sueldo',
    'bono',
    'prima',
    'pagaron',
    'me pagaron',
    'recibi',
  };

  static const Set<String> _stopWords = {
    'de',
    'en',
    'el',
    'la',
    'los',
    'las',
    'un',
    'una',
    'por',
    'para',
    'con',
    'del',
    'al',
    'mi',
    'a',
    'y',
    'pague',
    'pago',
    'gaste',
    'compre',
    'ahorro',
    'ahorre',
    'aporte',
    'ingreso',
  };

  ParsedChatIntent parse(
    String rawText, {
    required List<Category> categories,
    required List<FixedPayment> fixedPayments,
    required List<SavingsGoal> savingsGoals,
    DateTime? referenceDate,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return UnrecognizedIntent(
        rawText: rawText,
        reason: 'Escribe un gasto o ahorro, por ejemplo: "almuerzo 20mil".',
      );
    }

    // Fase 1: Normalización
    final normalized = TextNormalizer.normalize(trimmed);

    // Fase 2: Extracción de Fecha (antes que monto para no confundir "15/03")
    final dateResult = DateExtractor.extract(
      normalized,
      reference: referenceDate,
    );

    // Fase 3: Extracción de Monto
    final amountResult = AmountExtractor.extract(dateResult.remainingText);
    if (amountResult == null || amountResult.amount <= 0) {
      return UnrecognizedIntent(
        rawText: rawText,
        reason:
            'No detecté el monto. Intenta algo como "almuerzo 20mil" o "uber 14.5k".',
      );
    }

    final amount = amountResult.amount;
    final cleanText = amountResult.remainingText
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final tokens = cleanText.isEmpty ? <String>[] : cleanText.split(' ');
    final dateMillis = dateResult.date.millisecondsSinceEpoch;

    // Fase 4A: ¿Es un aporte a meta de ahorro?
    final hasSavingsTrigger = tokens.any(_savingsTriggers.contains);
    final matchedGoal = _matchGoal(cleanText, tokens, savingsGoals);
    if (hasSavingsTrigger ||
        (matchedGoal != null && _isExactGoalName(cleanText, matchedGoal))) {
      final desc = matchedGoal != null
          ? 'Ahorro ${matchedGoal.name}'
          : (cleanText.isEmpty
              ? 'Ahorro del hogar'
              : TextNormalizer.capitalizeFirst(cleanText));
      return SavingsContributionIntent(
        rawText: rawText,
        amount: amount,
        dateEpochMillis: dateMillis,
        description: desc,
        goalId: matchedGoal?.id,
        goalName: matchedGoal?.name,
      );
    }

    // Fase 4B: ¿Es un pago fijo?
    final hasFixedTrigger = tokens.any(_fixedTriggers.contains);
    final matchedFixed = _matchFixedPayment(cleanText, tokens, fixedPayments);
    if (matchedFixed != null &&
        (hasFixedTrigger || _isExactFixedName(cleanText, matchedFixed))) {
      return FixedPaymentIntent(
        rawText: rawText,
        amount: amount,
        dateEpochMillis: dateMillis,
        description: matchedFixed.name,
        fixedPaymentId: matchedFixed.id,
        fixedPaymentName: matchedFixed.name,
        categoryId: matchedFixed.categoryId,
      );
    }

    // Fase 4C: ¿Es un ingreso?
    final hasIncomeTrigger = tokens.any(_incomeTriggers.contains) ||
        cleanText.contains('me pagaron');
    if (hasIncomeTrigger) {
      final desc = cleanText.isEmpty
          ? 'Ingreso'
          : TextNormalizer.capitalizeFirst(cleanText);
      return IncomeIntent(
        rawText: rawText,
        amount: amount,
        dateEpochMillis: dateMillis,
        description: desc,
      );
    }

    // Fase 5: Gasto Variable + Match de Categoría por Diccionario
    final match = _matchCategory(cleanText, tokens, categories);
    final description = cleanText.isEmpty
        ? (match.categoryName ?? 'Gasto')
        : TextNormalizer.capitalizeFirst(cleanText);

    final learnable = _extractLearnableKeyword(tokens);

    return ExpenseIntent(
      rawText: rawText,
      amount: amount,
      dateEpochMillis: dateMillis,
      description: description,
      suggestedCategoryId: match.categoryId,
      matchedKeyword: match.matchedKeyword,
      confidence: match.confidence,
      learnableKeyword: learnable,
    );
  }

  SavingsGoal? _matchGoal(
    String cleanText,
    List<String> tokens,
    List<SavingsGoal> goals,
  ) {
    final activeGoals = goals.where((g) => g.active);
    for (final goal in activeGoals) {
      final goalNorm = TextNormalizer.normalize(goal.name);
      if (cleanText.contains(goalNorm)) return goal;
      final goalWords = goalNorm
          .split(' ')
          .where((w) => w.length >= 4 && !_stopWords.contains(w));
      for (final word in goalWords) {
        if (tokens.contains(word)) return goal;
      }
    }
    return null;
  }

  FixedPayment? _matchFixedPayment(
    String cleanText,
    List<String> tokens,
    List<FixedPayment> fixedPayments,
  ) {
    final active = fixedPayments.where((f) => f.active);
    for (final fp in active) {
      final fpNorm = TextNormalizer.normalize(fp.name);
      if (cleanText.contains(fpNorm)) return fp;
      final fpWords = fpNorm
          .split(' ')
          .where((w) => w.length >= 3 && !_stopWords.contains(w));
      for (final word in fpWords) {
        if (tokens.contains(word)) return fp;
      }
    }
    return null;
  }

  bool _isExactGoalName(String cleanText, SavingsGoal goal) {
    final goalNorm = TextNormalizer.normalize(goal.name);
    return cleanText == goalNorm;
  }

  bool _isExactFixedName(String cleanText, FixedPayment fp) {
    final fpNorm = TextNormalizer.normalize(fp.name);
    return cleanText == fpNorm;
  }

  _CategoryMatch _matchCategory(
    String cleanText,
    List<String> tokens,
    List<Category> categories,
  ) {
    final activeCats = categories.where((c) => c.active).toList();

    // 1. Coincidencia exacta por keyword o frase en el diccionario
    for (final cat in activeCats) {
      for (final kw in cat.keywords) {
        final normKw = TextNormalizer.normalize(kw);
        if (normKw.isEmpty) continue;
        if (normKw.contains(' ')) {
          if (cleanText.contains(normKw)) {
            return _CategoryMatch(
              categoryId: cat.id,
              categoryName: cat.name,
              matchedKeyword: normKw,
              confidence: 0.95,
            );
          }
        } else if (tokens.contains(normKw)) {
          return _CategoryMatch(
            categoryId: cat.id,
            categoryName: cat.name,
            matchedKeyword: normKw,
            confidence: 0.95,
          );
        }
      }
    }

    // 2. Coincidencia parcial por nombre de categoría
    for (final cat in activeCats) {
      final normName = TextNormalizer.normalize(cat.name);
      if (tokens.contains(normName) || cleanText.contains(normName)) {
        return _CategoryMatch(
          categoryId: cat.id,
          categoryName: cat.name,
          matchedKeyword: normName,
          confidence: 0.85,
        );
      }
    }

    // 3. Fallback a "otros" o la última categoría activa
    final fallback = activeCats.where((c) => c.id == 'otros').firstOrNull ??
        activeCats.lastOrNull;
    return _CategoryMatch(
      categoryId: fallback?.id ?? 'otros',
      categoryName: fallback?.name ?? 'Otros',
      matchedKeyword: null,
      confidence: 0.3,
    );
  }

  String? _extractLearnableKeyword(List<String> tokens) {
    for (final token in tokens) {
      if (token.length >= 2 &&
          !_stopWords.contains(token) &&
          RegExp(r'^[a-z0-9]+$').hasMatch(token)) {
        return token;
      }
    }
    return null;
  }
}

class _CategoryMatch {
  const _CategoryMatch({
    required this.categoryId,
    required this.categoryName,
    required this.matchedKeyword,
    required this.confidence,
  });

  final String categoryId;
  final String? categoryName;
  final String? matchedKeyword;
  final double confidence;
}
