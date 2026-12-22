import '../../domain/models/models.dart';

abstract interface class KoraRepository {
  bool get isCloudSynced;

  Future<void> ensureInitialized();

  // Streams reactivos en tiempo real
  Stream<HouseholdProfile> watchHousehold();
  Stream<List<Category>> watchCategories();
  Stream<List<AnnualPlan>> watchAnnualPlans();
  Stream<List<FixedPayment>> watchFixedPayments();
  Stream<List<FixedPaymentStatus>> watchFixedPaymentStatuses(int year, int month);
  Stream<List<OneTimePurchase>> watchOneTimePurchases(int year);
  Stream<List<SavingsGoal>> watchSavingsGoals();
  Stream<List<GoalContribution>> watchGoalContributions(String goalId);
  Stream<List<Transaction>> watchTransactions();

  // Hogar y Categorías
  Future<void> updateHouseholdName(String name);
  Future<void> saveCategory(Category category);
  Future<void> deleteCategory(String categoryId);
  Future<void> learnCategoryKeyword(String categoryId, String keyword);
  Future<void> removeCategoryKeyword(String categoryId, String keyword);

  // Plan Anual
  Future<void> saveAnnualPlan(AnnualPlan plan);
  Future<void> cloneAnnualPlan(int fromYear, int toYear);

  // Pagos Fijos
  Future<void> saveFixedPayment(FixedPayment payment);
  Future<void> deleteFixedPayment(String fixedPaymentId);
  Future<void> markFixedPaymentPaid({
    required FixedPayment payment,
    required int year,
    required int month,
    required int actualAmount,
    required String paidBy,
    int? dateEpochMillis,
    String? originalChatText,
  });
  Future<void> unmarkFixedPaymentPaid(FixedPaymentStatus status);

  // Compras 1 Sola Vez
  Future<void> saveOneTimePurchase(OneTimePurchase purchase);
  Future<void> deleteOneTimePurchase(String purchaseId);
  Future<void> executeOneTimePurchase({
    required OneTimePurchase purchase,
    required int actualAmount,
    required String executedBy,
  });

  // Metas de Ahorro
  Future<void> saveSavingsGoal(SavingsGoal goal);
  Future<void> deleteSavingsGoal(String goalId);
  Future<void> addGoalContribution({
    required SavingsGoal goal,
    required int amount,
    required String recordedBy,
    String note = '',
    int? dateEpochMillis,
    String? originalChatText,
  });

  // Transacciones
  Future<void> saveTransaction(Transaction transaction);
  Future<void> deleteTransaction(String transactionId);
}
