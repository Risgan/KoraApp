import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/preferences/profile_preferences.dart';
import '../../data/repositories/kora_repository.dart';
import '../../domain/models/models.dart';
import '../../domain/parser/chat_expense_parser.dart';
import '../../domain/parser/parsed_chat_intent.dart';
import '../../domain/services/budget_calculator.dart';

class ChatEntry {
  ChatEntry({
    required this.id,
    required this.rawText,
    required this.senderId,
    required this.timestampMillis,
    required this.intent,
    this.confirmed = false,
    this.confirmedTransactionId,
    this.overrideCategoryId,
    this.learnedNote,
  });

  final String id;
  final String rawText;
  final String senderId;
  final int timestampMillis;
  final ParsedChatIntent intent;
  bool confirmed;
  String? confirmedTransactionId;
  String? overrideCategoryId;
  String? learnedNote;
}

class KoraProvider extends ChangeNotifier {
  KoraProvider({
    required KoraRepository repository,
    required ProfilePreferences preferences,
  })  : _repo = repository,
        _prefs = preferences {
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _activeMember = _prefs.getActiveMember();
    _hasSeenOnboarding = _prefs.getHasSeenOnboarding();
    _themeMode = _prefs.getThemeMode();
    _remindersEnabled = _prefs.getRemindersEnabled();
    _reminderHour = _prefs.getReminderHour();
    _initStreams();
  }

  final KoraRepository _repo;
  final ProfilePreferences _prefs;
  final ChatExpenseParser _parser = const ChatExpenseParser();
  final Uuid _uuid = const Uuid();

  bool get isCloudSynced => _repo.isCloudSynced;

  MemberProfile? _activeMember;
  MemberProfile? get activeMember => _activeMember;

  bool _hasSeenOnboarding = false;
  bool get hasSeenOnboarding => _hasSeenOnboarding;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _remindersEnabled = true;
  bool get remindersEnabled => _remindersEnabled;

  int _reminderHour = 9;
  int get reminderHour => _reminderHour;

  int _selectedYear = DateTime.now().year;
  int get selectedYear => _selectedYear;

  int _selectedMonth = DateTime.now().month;
  int get selectedMonth => _selectedMonth;

  HouseholdProfile _household = const HouseholdProfile();
  HouseholdProfile get household => _household;

  List<Category> _categories = const [];
  List<Category> get categories => _categories;

  List<AnnualPlan> _annualPlans = const [];
  List<AnnualPlan> get annualPlans => _annualPlans;

  List<FixedPayment> _fixedPayments = const [];
  List<FixedPayment> get fixedPayments => _fixedPayments;

  List<FixedPaymentStatus> _fixedStatuses = const [];
  List<FixedPaymentStatus> get fixedStatuses => _fixedStatuses;

  List<OneTimePurchase> _oneTimePurchases = const [];
  List<OneTimePurchase> get oneTimePurchases => _oneTimePurchases;

  List<SavingsGoal> _savingsGoals = const [];
  List<SavingsGoal> get savingsGoals => _savingsGoals;

  List<Transaction> _transactions = const [];
  List<Transaction> get transactions => _transactions;

  final List<ChatEntry> _chatEntries = [];
  List<ChatEntry> get chatEntries => List.unmodifiable(_chatEntries);

  StreamSubscription? _subHousehold;
  StreamSubscription? _subCategories;
  StreamSubscription? _subPlans;
  StreamSubscription? _subFixed;
  StreamSubscription? _subFixedStatuses;
  StreamSubscription? _subOneTime;
  StreamSubscription? _subGoals;
  StreamSubscription? _subTransactions;

  void _initStreams() {
    _subHousehold = _repo.watchHousehold().listen((data) {
      _household = data;
      notifyListeners();
    });
    _subCategories = _repo.watchCategories().listen((data) {
      _categories = data;
      notifyListeners();
    });
    _subPlans = _repo.watchAnnualPlans().listen((data) {
      _annualPlans = data;
      notifyListeners();
    });
    _subFixed = _repo.watchFixedPayments().listen((data) {
      _fixedPayments = data;
      notifyListeners();
    });
    _subGoals = _repo.watchSavingsGoals().listen((data) {
      _savingsGoals = data;
      notifyListeners();
    });
    _subTransactions = _repo.watchTransactions().listen((data) {
      _transactions = data;
      notifyListeners();
    });
    _bindYearMonthStreams();
  }

  void _bindYearMonthStreams() {
    _subFixedStatuses?.cancel();
    _subFixedStatuses = _repo
        .watchFixedPaymentStatuses(_selectedYear, _selectedMonth)
        .listen((data) {
      _fixedStatuses = data;
      notifyListeners();
    });

    _subOneTime?.cancel();
    _subOneTime = _repo.watchOneTimePurchases(_selectedYear).listen((data) {
      _oneTimePurchases = data;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subHousehold?.cancel();
    _subCategories?.cancel();
    _subPlans?.cancel();
    _subFixed?.cancel();
    _subFixedStatuses?.cancel();
    _subOneTime?.cancel();
    _subGoals?.cancel();
    _subTransactions?.cancel();
    super.dispose();
  }

  // --- Sesión y Preferencias ---

  Future<void> selectMember(MemberProfile member) async {
    _activeMember = member;
    await _prefs.setActiveMember(member);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_hasSeenOnboarding) return;
    _hasSeenOnboarding = true;
    await _prefs.setHasSeenOnboarding(true);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    _remindersEnabled = enabled;
    await _prefs.setRemindersEnabled(enabled);
    notifyListeners();
  }

  Future<void> setReminderHour(int hour) async {
    _reminderHour = hour;
    await _prefs.setReminderHour(hour);
    notifyListeners();
  }

  void setSelectedYear(int year) {
    if (_selectedYear == year) return;
    _selectedYear = year;
    _bindYearMonthStreams();
    notifyListeners();
  }

  void setSelectedMonth(int month) {
    final clamped = month.clamp(1, 12);
    if (_selectedMonth == clamped) return;
    _selectedMonth = clamped;
    _bindYearMonthStreams();
    notifyListeners();
  }

  void setYearMonth(int year, int month) {
    _selectedYear = year;
    _selectedMonth = month.clamp(1, 12);
    _bindYearMonthStreams();
    notifyListeners();
  }

  // --- Helpers de consulta y cálculos ---

  Category? categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return _categories.isNotEmpty ? _categories.last : null;
  }

  AnnualPlan? planForYear(int year) {
    for (final p in _annualPlans) {
      if (p.year == year) return p;
    }
    return null;
  }

  FixedPaymentStatus? statusForFixedPayment(String fixedPaymentId) {
    for (final s in _fixedStatuses) {
      if (s.fixedPaymentId == fixedPaymentId) return s;
    }
    return null;
  }

  MonthlySummary monthlySummary(int year, int month) {
    return BudgetCalculator.calculateMonthly(
      year: year,
      month: month,
      plan: planForYear(year),
      transactions: _transactions,
    );
  }

  MonthlySummary get currentMonthSummary {
    final now = DateTime.now();
    return monthlySummary(now.year, now.month);
  }

  AnnualSummary annualSummary(int year) {
    return BudgetCalculator.calculateAnnual(
      year: year,
      plan: planForYear(year),
      transactions: _transactions,
    );
  }

  Stream<List<GoalContribution>> watchGoalContributions(String goalId) =>
      _repo.watchGoalContributions(goalId);

  // --- Acciones del Chat Rápido ---

  ChatEntry sendChatMessage(String rawText) {
    final senderId = (_activeMember ?? MemberProfile.johnRueda).id;
    final intent = _parser.parse(
      rawText,
      categories: _categories,
      fixedPayments: _fixedPayments,
      savingsGoals: _savingsGoals,
    );
    final entry = ChatEntry(
      id: _uuid.v4(),
      rawText: rawText.trim(),
      senderId: senderId,
      timestampMillis: DateTime.now().millisecondsSinceEpoch,
      intent: intent,
    );
    _chatEntries.add(entry);
    notifyListeners();
    return entry;
  }

  Future<void> changeChatEntryCategory(
    ChatEntry entry,
    String newCategoryId,
  ) async {
    entry.overrideCategoryId = newCategoryId;
    final kw = entry.intent.learnableKeyword;
    if (kw != null && kw.length >= 2) {
      await _repo.learnCategoryKeyword(newCategoryId, kw);
      final catName = categoryById(newCategoryId)?.name ?? newCategoryId;
      entry.learnedNote = 'Recordaré "$kw" como $catName';
    }
    notifyListeners();
  }

  Future<Transaction?> confirmChatEntry(ChatEntry entry) async {
    if (entry.confirmed) return null;
    final intent = entry.intent;
    final memberId = entry.senderId;

    switch (intent) {
      case ExpenseIntent():
        final catId = entry.overrideCategoryId ?? intent.suggestedCategoryId;
        final dt = DateTime.fromMillisecondsSinceEpoch(intent.dateEpochMillis);
        final tx = Transaction(
          id: _uuid.v4(),
          type: TransactionType.expense,
          amount: intent.amount,
          categoryId: catId,
          description: intent.description,
          dateEpochMillis: intent.dateEpochMillis,
          year: dt.year,
          month: dt.month,
          day: dt.day,
          recordedBy: memberId,
          originalChatText: entry.rawText,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        );
        await _repo.saveTransaction(tx);
        entry.confirmed = true;
        entry.confirmedTransactionId = tx.id;
        notifyListeners();
        return tx;

      case FixedPaymentIntent():
        final fp = _fixedPayments
            .where((f) => f.id == intent.fixedPaymentId)
            .firstOrNull;
        final dt = DateTime.fromMillisecondsSinceEpoch(intent.dateEpochMillis);
        if (fp != null) {
          await _repo.markFixedPaymentPaid(
            payment: fp,
            year: dt.year,
            month: dt.month,
            actualAmount: intent.amount,
            paidBy: memberId,
            dateEpochMillis: intent.dateEpochMillis,
            originalChatText: entry.rawText,
          );
          entry.confirmed = true;
          notifyListeners();
          return null;
        }
        return null;

      case SavingsContributionIntent():
        final goal = intent.goalId != null
            ? _savingsGoals.where((g) => g.id == intent.goalId).firstOrNull
            : _savingsGoals.firstOrNull;
        if (goal != null) {
          await _repo.addGoalContribution(
            goal: goal,
            amount: intent.amount,
            recordedBy: memberId,
            note: 'Desde Chat Rápido',
            dateEpochMillis: intent.dateEpochMillis,
            originalChatText: entry.rawText,
          );
          entry.confirmed = true;
          notifyListeners();
          return null;
        } else {
          final dt =
              DateTime.fromMillisecondsSinceEpoch(intent.dateEpochMillis);
          final tx = Transaction(
            id: _uuid.v4(),
            type: TransactionType.savings,
            amount: intent.amount,
            categoryId: 'otros',
            description: intent.description,
            dateEpochMillis: intent.dateEpochMillis,
            year: dt.year,
            month: dt.month,
            day: dt.day,
            recordedBy: memberId,
            originalChatText: entry.rawText,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          );
          await _repo.saveTransaction(tx);
          entry.confirmed = true;
          entry.confirmedTransactionId = tx.id;
          notifyListeners();
          return tx;
        }

      case IncomeIntent():
        final dt = DateTime.fromMillisecondsSinceEpoch(intent.dateEpochMillis);
        final tx = Transaction(
          id: _uuid.v4(),
          type: TransactionType.income,
          amount: intent.amount,
          categoryId: 'otros',
          description: intent.description,
          dateEpochMillis: intent.dateEpochMillis,
          year: dt.year,
          month: dt.month,
          day: dt.day,
          recordedBy: memberId,
          originalChatText: entry.rawText,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        );
        await _repo.saveTransaction(tx);
        entry.confirmed = true;
        entry.confirmedTransactionId = tx.id;
        notifyListeners();
        return tx;

      case UnrecognizedIntent():
        return null;
    }
  }

  void dismissChatEntry(String entryId) {
    _chatEntries.removeWhere((e) => e.id == entryId);
    notifyListeners();
  }

  // --- Operaciones CRUD delegadas al repositorio ---

  Future<void> updateHouseholdName(String name) =>
      _repo.updateHouseholdName(name);

  Future<void> saveCategory(Category category) => _repo.saveCategory(category);

  Future<void> deleteCategory(String categoryId) =>
      _repo.deleteCategory(categoryId);

  Future<void> learnKeyword(String categoryId, String keyword) =>
      _repo.learnCategoryKeyword(categoryId, keyword);

  Future<void> removeKeyword(String categoryId, String keyword) =>
      _repo.removeCategoryKeyword(categoryId, keyword);

  Future<void> saveAnnualPlan(AnnualPlan plan) => _repo.saveAnnualPlan(plan);

  Future<void> createOrCloneYear(int newYear, {int? cloneFromYear}) async {
    if (cloneFromYear != null) {
      await _repo.cloneAnnualPlan(cloneFromYear, newYear);
    } else {
      await _repo.saveAnnualPlan(
        AnnualPlan(
          year: newYear,
          estimatedMonthlyIncome: 0,
          categoryBudgets: {for (final c in _categories) c.id: 0},
        ),
      );
    }
    setSelectedYear(newYear);
  }

  Future<void> saveFixedPayment(FixedPayment payment) =>
      _repo.saveFixedPayment(payment);

  Future<void> deleteFixedPayment(String id) => _repo.deleteFixedPayment(id);

  Future<void> markFixedPaymentPaid({
    required FixedPayment payment,
    required int year,
    required int month,
    required int actualAmount,
  }) =>
      _repo.markFixedPaymentPaid(
        payment: payment,
        year: year,
        month: month,
        actualAmount: actualAmount,
        paidBy: (_activeMember ?? MemberProfile.johnRueda).id,
      );

  Future<void> unmarkFixedPaymentPaid(FixedPaymentStatus status) =>
      _repo.unmarkFixedPaymentPaid(status);

  Future<void> saveOneTimePurchase(OneTimePurchase purchase) =>
      _repo.saveOneTimePurchase(purchase);

  Future<void> deleteOneTimePurchase(String id) =>
      _repo.deleteOneTimePurchase(id);

  Future<void> executeOneTimePurchase({
    required OneTimePurchase purchase,
    required int actualAmount,
  }) =>
      _repo.executeOneTimePurchase(
        purchase: purchase,
        actualAmount: actualAmount,
        executedBy: (_activeMember ?? MemberProfile.johnRueda).id,
      );

  Future<void> saveSavingsGoal(SavingsGoal goal) =>
      _repo.saveSavingsGoal(goal);

  Future<void> deleteSavingsGoal(String id) => _repo.deleteSavingsGoal(id);

  Future<void> addGoalContribution({
    required SavingsGoal goal,
    required int amount,
    String note = '',
  }) =>
      _repo.addGoalContribution(
        goal: goal,
        amount: amount,
        recordedBy: (_activeMember ?? MemberProfile.johnRueda).id,
        note: note,
      );

  Future<void> saveTransaction(Transaction tx) => _repo.saveTransaction(tx);

  Future<void> deleteTransaction(String id) => _repo.deleteTransaction(id);
}
