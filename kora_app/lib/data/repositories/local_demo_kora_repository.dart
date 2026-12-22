import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/models.dart';
import '../../domain/parser/text_normalizer.dart';
import 'default_household_seed.dart';
import 'kora_repository.dart';

/// Repositorio local persistido en SharedPreferences para operar 100% offline
/// o antes de configurar `google-services.json`.
class LocalDemoKoraRepository implements KoraRepository {
  LocalDemoKoraRepository._(this._prefs);

  static const _storageKey = 'kora_local_db_v1';
  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();

  late HouseholdProfile _household;
  late List<Category> _categories;
  late List<AnnualPlan> _annualPlans;
  late List<FixedPayment> _fixedPayments;
  late List<FixedPaymentStatus> _fixedStatuses;
  late List<OneTimePurchase> _oneTimePurchases;
  late List<SavingsGoal> _savingsGoals;
  late List<GoalContribution> _contributions;
  late List<Transaction> _transactions;

  final _changeController = StreamController<void>.broadcast();

  static Future<LocalDemoKoraRepository> create(SharedPreferences prefs) async {
    final repo = LocalDemoKoraRepository._(prefs);
    await repo.ensureInitialized();
    return repo;
  }

  @override
  bool get isCloudSynced => false;

  @override
  Future<void> ensureInitialized() async {
    final raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _household = HouseholdProfile.fromMap(
          Map<String, dynamic>.from(data['household'] ?? const {}),
        );
        _categories = (data['categories'] as List? ?? const [])
            .map((e) => Category.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _annualPlans = (data['annualPlans'] as List? ?? const [])
            .map((e) => AnnualPlan.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _fixedPayments = (data['fixedPayments'] as List? ?? const [])
            .map((e) => FixedPayment.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _fixedStatuses = (data['fixedStatuses'] as List? ?? const [])
            .map((e) => FixedPaymentStatus.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _oneTimePurchases = (data['oneTimePurchases'] as List? ?? const [])
            .map((e) => OneTimePurchase.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _savingsGoals = (data['savingsGoals'] as List? ?? const [])
            .map((e) => SavingsGoal.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _contributions = (data['contributions'] as List? ?? const [])
            .map((e) => GoalContribution.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _transactions = (data['transactions'] as List? ?? const [])
            .map((e) => Transaction.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        if (_migrateLegacyPalette()) {
          await _persist();
        }
        return;
      } catch (_) {
        // Si falló la deserialización, recargamos semilla limpia
      }
    }

    final currentYear = DateTime.now().year;
    _household = DefaultHouseholdSeed.household();
    _categories = DefaultHouseholdSeed.categories();
    _annualPlans = [DefaultHouseholdSeed.annualPlan(currentYear)];
    _fixedPayments = DefaultHouseholdSeed.fixedPayments();
    _fixedStatuses = DefaultHouseholdSeed.initialFixedStatuses();
    _oneTimePurchases = DefaultHouseholdSeed.oneTimePurchases(currentYear);
    _savingsGoals = DefaultHouseholdSeed.savingsGoals();
    _contributions = DefaultHouseholdSeed.initialContributions();
    _transactions = DefaultHouseholdSeed.initialTransactions();
    await _persist();
  }

  /// Migra colores legacy (terracota/café/ámbar) a la nueva paleta Esmeralda/Zafiro.
  bool _migrateLegacyPalette() {
    const legacyMap = <int, int>{
      0xFFD96B43: 0xFF10B981,
      0xFF1E5B4C: 0xFF0F766E,
      0xFFC9922E: 0xFF0284C7,
      0xFF3A6E98: 0xFF2563EB,
      0xFFB85475: 0xFFEC4899,
      0xFF7A5BA8: 0xFF6366F1,
      0xFF527D5A: 0xFF14B8A6,
      0xFF757E7A: 0xFF64748B,
    };
    var changed = false;
    _categories = _categories.map((c) {
      final mapped = legacyMap[c.colorHex];
      if (mapped != null) {
        changed = true;
        return c.copyWith(colorHex: mapped);
      }
      return c;
    }).toList();
    _savingsGoals = _savingsGoals.map((g) {
      final mapped = legacyMap[g.colorHex];
      if (mapped != null) {
        changed = true;
        return g.copyWith(colorHex: mapped);
      }
      return g;
    }).toList();
    return changed;
  }

  Future<void> _persist() async {
    final payload = {
      'household': _household.toMap(),
      'categories': _categories.map((e) => e.toMap()).toList(),
      'annualPlans': _annualPlans.map((e) => e.toMap()).toList(),
      'fixedPayments': _fixedPayments.map((e) => e.toMap()).toList(),
      'fixedStatuses': _fixedStatuses.map((e) => e.toMap()).toList(),
      'oneTimePurchases': _oneTimePurchases.map((e) => e.toMap()).toList(),
      'savingsGoals': _savingsGoals.map((e) => e.toMap()).toList(),
      'contributions': _contributions.map((e) => e.toMap()).toList(),
      'transactions': _transactions.map((e) => e.toMap()).toList(),
    };
    await _prefs.setString(_storageKey, jsonEncode(payload));
    if (!_changeController.isClosed) {
      _changeController.add(null);
    }
  }

  Stream<T> _reactiveStream<T>(T Function() snapshot) async* {
    yield snapshot();
    await for (final _ in _changeController.stream) {
      yield snapshot();
    }
  }

  @override
  Stream<HouseholdProfile> watchHousehold() => _reactiveStream(() => _household);

  @override
  Stream<List<Category>> watchCategories() => _reactiveStream(
        () => _categories.where((c) => c.active).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      );

  @override
  Stream<List<AnnualPlan>> watchAnnualPlans() => _reactiveStream(
        () => [..._annualPlans]..sort((a, b) => a.year.compareTo(b.year)),
      );

  @override
  Stream<List<FixedPayment>> watchFixedPayments() => _reactiveStream(
        () => _fixedPayments.where((f) => f.active).toList()
          ..sort((a, b) => a.dueDay.compareTo(b.dueDay)),
      );

  @override
  Stream<List<FixedPaymentStatus>> watchFixedPaymentStatuses(
    int year,
    int month,
  ) =>
      _reactiveStream(
        () => _fixedStatuses
            .where((s) => s.year == year && s.month == month)
            .toList(),
      );

  @override
  Stream<List<OneTimePurchase>> watchOneTimePurchases(int year) =>
      _reactiveStream(
        () => _oneTimePurchases.where((p) => p.year == year).toList()
          ..sort((a, b) => a.month.compareTo(b.month)),
      );

  @override
  Stream<List<SavingsGoal>> watchSavingsGoals() => _reactiveStream(
        () => _savingsGoals.where((g) => g.active).toList(),
      );

  @override
  Stream<List<GoalContribution>> watchGoalContributions(String goalId) =>
      _reactiveStream(
        () => _contributions.where((c) => c.goalId == goalId).toList()
          ..sort((a, b) => b.dateEpochMillis.compareTo(a.dateEpochMillis)),
      );

  @override
  Stream<List<Transaction>> watchTransactions() => _reactiveStream(
        () => [..._transactions]
          ..sort((a, b) => b.dateEpochMillis.compareTo(a.dateEpochMillis)),
      );

  @override
  Future<void> updateHouseholdName(String name) async {
    _household = _household.copyWith(
      name: name,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _persist();
  }

  @override
  Future<void> saveCategory(Category category) async {
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      _categories[idx] = category;
    } else {
      _categories.add(category);
    }
    await _persist();
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final idx = _categories.indexWhere((c) => c.id == categoryId);
    if (idx >= 0) {
      _categories[idx] = _categories[idx].copyWith(active: false);
      await _persist();
    }
  }

  @override
  Future<void> learnCategoryKeyword(String categoryId, String keyword) async {
    final norm = TextNormalizer.normalize(keyword);
    if (norm.length < 2) return;
    final idx = _categories.indexWhere((c) => c.id == categoryId);
    if (idx >= 0) {
      final existing = _categories[idx].keywords;
      if (!existing.contains(norm)) {
        _categories[idx] = _categories[idx].copyWith(
          keywords: [...existing, norm],
        );
        await _persist();
      }
    }
  }

  @override
  Future<void> removeCategoryKeyword(String categoryId, String keyword) async {
    final idx = _categories.indexWhere((c) => c.id == categoryId);
    if (idx >= 0) {
      _categories[idx] = _categories[idx].copyWith(
        keywords: _categories[idx].keywords.where((k) => k != keyword).toList(),
      );
      await _persist();
    }
  }

  @override
  Future<void> saveAnnualPlan(AnnualPlan plan) async {
    final updated =
        plan.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch);
    final idx = _annualPlans.indexWhere((p) => p.year == plan.year);
    if (idx >= 0) {
      _annualPlans[idx] = updated;
    } else {
      _annualPlans.add(updated);
    }
    await _persist();
  }

  @override
  Future<void> cloneAnnualPlan(int fromYear, int toYear) async {
    final source = _annualPlans.where((p) => p.year == fromYear).firstOrNull ??
        DefaultHouseholdSeed.annualPlan(toYear);
    await saveAnnualPlan(
      source.copyWith(
        year: toYear,
        categoryBudgets: Map<String, int>.from(source.categoryBudgets),
      ),
    );
  }

  @override
  Future<void> saveFixedPayment(FixedPayment payment) async {
    final idx = _fixedPayments.indexWhere((f) => f.id == payment.id);
    if (idx >= 0) {
      _fixedPayments[idx] = payment;
    } else {
      _fixedPayments.add(payment);
    }
    await _persist();
  }

  @override
  Future<void> deleteFixedPayment(String fixedPaymentId) async {
    final idx = _fixedPayments.indexWhere((f) => f.id == fixedPaymentId);
    if (idx >= 0) {
      _fixedPayments[idx] = _fixedPayments[idx].copyWith(active: false);
      await _persist();
    }
  }

  @override
  Future<void> markFixedPaymentPaid({
    required FixedPayment payment,
    required int year,
    required int month,
    required int actualAmount,
    required String paidBy,
    int? dateEpochMillis,
    String? originalChatText,
  }) async {
    final nowMillis = dateEpochMillis ?? DateTime.now().millisecondsSinceEpoch;
    final dt = DateTime.fromMillisecondsSinceEpoch(nowMillis);
    final txId = _uuid.v4();
    final statusId = FixedPaymentStatus.buildId(year, month, payment.id);

    _transactions.add(
      Transaction(
        id: txId,
        type: TransactionType.fixedPayment,
        amount: actualAmount,
        categoryId: payment.categoryId,
        description: payment.name,
        dateEpochMillis: nowMillis,
        year: year,
        month: month,
        day: dt.day,
        recordedBy: paidBy,
        originalChatText: originalChatText,
        referenceId: payment.id,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    final status = FixedPaymentStatus(
      id: statusId,
      fixedPaymentId: payment.id,
      year: year,
      month: month,
      paid: true,
      actualAmount: actualAmount,
      paidAt: nowMillis,
      paidBy: paidBy,
      transactionId: txId,
    );
    _fixedStatuses.removeWhere((s) => s.id == statusId);
    _fixedStatuses.add(status);
    await _persist();
  }

  @override
  Future<void> unmarkFixedPaymentPaid(FixedPaymentStatus status) async {
    _fixedStatuses.removeWhere((s) => s.id == status.id);
    if (status.transactionId != null) {
      _transactions.removeWhere((t) => t.id == status.transactionId);
    }
    await _persist();
  }

  @override
  Future<void> saveOneTimePurchase(OneTimePurchase purchase) async {
    final idx = _oneTimePurchases.indexWhere((p) => p.id == purchase.id);
    if (idx >= 0) {
      _oneTimePurchases[idx] = purchase;
    } else {
      _oneTimePurchases.add(purchase);
    }
    await _persist();
  }

  @override
  Future<void> deleteOneTimePurchase(String purchaseId) async {
    _oneTimePurchases.removeWhere((p) => p.id == purchaseId);
    await _persist();
  }

  @override
  Future<void> executeOneTimePurchase({
    required OneTimePurchase purchase,
    required int actualAmount,
    required String executedBy,
  }) async {
    final now = DateTime.now();
    final nowMillis = now.millisecondsSinceEpoch;
    final txId = _uuid.v4();

    _transactions.add(
      Transaction(
        id: txId,
        type: TransactionType.oneTimePurchase,
        amount: actualAmount,
        categoryId: purchase.categoryId,
        description: purchase.name,
        dateEpochMillis: nowMillis,
        year: purchase.year,
        month: purchase.month,
        day: now.day,
        recordedBy: executedBy,
        referenceId: purchase.id,
        createdAt: nowMillis,
      ),
    );

    final idx = _oneTimePurchases.indexWhere((p) => p.id == purchase.id);
    if (idx >= 0) {
      _oneTimePurchases[idx] = purchase.copyWith(
        actualAmount: actualAmount,
        status: PurchaseStatus.executed,
        executedAt: nowMillis,
        executedBy: executedBy,
        transactionId: txId,
      );
    }
    await _persist();
  }

  @override
  Future<void> saveSavingsGoal(SavingsGoal goal) async {
    final idx = _savingsGoals.indexWhere((g) => g.id == goal.id);
    if (idx >= 0) {
      _savingsGoals[idx] = goal;
    } else {
      _savingsGoals.add(goal);
    }
    await _persist();
  }

  @override
  Future<void> deleteSavingsGoal(String goalId) async {
    final idx = _savingsGoals.indexWhere((g) => g.id == goalId);
    if (idx >= 0) {
      _savingsGoals[idx] = _savingsGoals[idx].copyWith(active: false);
      await _persist();
    }
  }

  @override
  Future<void> addGoalContribution({
    required SavingsGoal goal,
    required int amount,
    required String recordedBy,
    String note = '',
    int? dateEpochMillis,
    String? originalChatText,
  }) async {
    final nowMillis = dateEpochMillis ?? DateTime.now().millisecondsSinceEpoch;
    final dt = DateTime.fromMillisecondsSinceEpoch(nowMillis);
    final txId = _uuid.v4();
    final contribId = _uuid.v4();

    _contributions.add(
      GoalContribution(
        id: contribId,
        goalId: goal.id,
        amount: amount,
        dateEpochMillis: nowMillis,
        recordedBy: recordedBy,
        note: note,
        transactionId: txId,
      ),
    );

    final idx = _savingsGoals.indexWhere((g) => g.id == goal.id);
    if (idx >= 0) {
      _savingsGoals[idx] = _savingsGoals[idx].copyWith(
        currentAmount: _savingsGoals[idx].currentAmount + amount,
      );
    }

    _transactions.add(
      Transaction(
        id: txId,
        type: TransactionType.savings,
        amount: amount,
        categoryId: 'otros',
        description: 'Ahorro ${goal.name}',
        dateEpochMillis: nowMillis,
        year: dt.year,
        month: dt.month,
        day: dt.day,
        recordedBy: recordedBy,
        originalChatText: originalChatText,
        referenceId: goal.id,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _persist();
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    final idx = _transactions.indexWhere((t) => t.id == transaction.id);
    if (idx >= 0) {
      _transactions[idx] = transaction;
    } else {
      _transactions.add(transaction);
    }
    await _persist();
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    _transactions.removeWhere((t) => t.id == transactionId);
    await _persist();
  }
}
