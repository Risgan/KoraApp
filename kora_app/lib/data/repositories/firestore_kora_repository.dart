import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/models/models.dart';
import '../../domain/parser/text_normalizer.dart';
import 'default_household_seed.dart';
import 'kora_repository.dart';

class FirestoreKoraRepository implements KoraRepository {
  FirestoreKoraRepository(this._firestore);

  final fs.FirebaseFirestore _firestore;
  final Uuid _uuid = const Uuid();

  @override
  bool get isCloudSynced => true;

  fs.DocumentReference<Map<String, dynamic>> get _householdDoc =>
      _firestore.collection('households').doc(AppConstants.householdId);

  fs.CollectionReference<Map<String, dynamic>> get _categoriesCol =>
      _householdDoc.collection('categories');

  fs.CollectionReference<Map<String, dynamic>> get _annualPlansCol =>
      _householdDoc.collection('annualPlans');

  fs.CollectionReference<Map<String, dynamic>> get _fixedPaymentsCol =>
      _householdDoc.collection('fixedPayments');

  fs.CollectionReference<Map<String, dynamic>> get _fixedStatusesCol =>
      _householdDoc.collection('fixedPaymentStatuses');

  fs.CollectionReference<Map<String, dynamic>> get _oneTimeCol =>
      _householdDoc.collection('oneTimePurchases');

  fs.CollectionReference<Map<String, dynamic>> get _goalsCol =>
      _householdDoc.collection('savingsGoals');

  fs.CollectionReference<Map<String, dynamic>> get _transactionsCol =>
      _householdDoc.collection('transactions');

  @override
  Future<void> ensureInitialized() async {
    final doc = await _householdDoc.get();
    if (!doc.exists) {
      final batch = _firestore.batch();
      batch.set(_householdDoc, DefaultHouseholdSeed.household().toMap());
      for (final cat in DefaultHouseholdSeed.categories()) {
        batch.set(_categoriesCol.doc(cat.id), cat.toMap());
      }
      final currentYear = DateTime.now().year;
      batch.set(
        _annualPlansCol.doc('$currentYear'),
        DefaultHouseholdSeed.emptyAnnualPlan(currentYear).toMap(),
      );
      await batch.commit();
    }
  }

  @override
  Stream<HouseholdProfile> watchHousehold() {
    return _householdDoc.snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return DefaultHouseholdSeed.household();
      }
      return HouseholdProfile.fromMap(snap.data()!, id: snap.id);
    });
  }

  @override
  Stream<List<Category>> watchCategories() {
    return _categoriesCol.orderBy('sortOrder').snapshots().map(
          (snap) => snap.docs
              .map((d) => Category.fromMap(d.data(), id: d.id))
              .where((c) => c.active)
              .toList(),
        );
  }

  @override
  Stream<List<AnnualPlan>> watchAnnualPlans() {
    return _annualPlansCol.orderBy('year').snapshots().map(
          (snap) => snap.docs
              .map((d) => AnnualPlan.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  @override
  Stream<List<FixedPayment>> watchFixedPayments() {
    return _fixedPaymentsCol.orderBy('dueDay').snapshots().map(
          (snap) => snap.docs
              .map((d) => FixedPayment.fromMap(d.data(), id: d.id))
              .where((f) => f.active)
              .toList(),
        );
  }

  @override
  Stream<List<FixedPaymentStatus>> watchFixedPaymentStatuses(
    int year,
    int month,
  ) {
    return _fixedStatusesCol
        .where('year', isEqualTo: year)
        .where('month', isEqualTo: month)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => FixedPaymentStatus.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  @override
  Stream<List<OneTimePurchase>> watchOneTimePurchases(int year) {
    return _oneTimeCol.where('year', isEqualTo: year).snapshots().map(
      (snap) {
        final list = snap.docs
            .map((d) => OneTimePurchase.fromMap(d.data(), id: d.id))
            .toList()
          ..sort((a, b) => a.month.compareTo(b.month));
        return list;
      },
    );
  }

  @override
  Stream<List<SavingsGoal>> watchSavingsGoals() {
    return _goalsCol.orderBy('createdAt').snapshots().map(
          (snap) => snap.docs
              .map((d) => SavingsGoal.fromMap(d.data(), id: d.id))
              .where((g) => g.active)
              .toList(),
        );
  }

  @override
  Stream<List<GoalContribution>> watchGoalContributions(String goalId) {
    return _goalsCol
        .doc(goalId)
        .collection('contributions')
        .orderBy('dateEpochMillis', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => GoalContribution.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  @override
  Stream<List<Transaction>> watchTransactions() {
    return _transactionsCol
        .orderBy('dateEpochMillis', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => Transaction.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  @override
  Future<void> updateHouseholdName(String name) async {
    await _householdDoc.set(
      {
        'name': name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      },
      fs.SetOptions(merge: true),
    );
  }

  @override
  Future<void> saveCategory(Category category) async {
    await _categoriesCol.doc(category.id).set(category.toMap());
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    await _categoriesCol.doc(categoryId).update({'active': false});
  }

  @override
  Future<void> learnCategoryKeyword(String categoryId, String keyword) async {
    final norm = TextNormalizer.normalize(keyword);
    if (norm.length < 2) return;
    await _categoriesCol.doc(categoryId).update({
      'keywords': fs.FieldValue.arrayUnion([norm]),
    });
  }

  @override
  Future<void> removeCategoryKeyword(String categoryId, String keyword) async {
    await _categoriesCol.doc(categoryId).update({
      'keywords': fs.FieldValue.arrayRemove([keyword]),
    });
  }

  @override
  Future<void> saveAnnualPlan(AnnualPlan plan) async {
    await _annualPlansCol.doc('${plan.year}').set(
          plan
              .copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch)
              .toMap(),
        );
  }

  @override
  Future<void> cloneAnnualPlan(int fromYear, int toYear) async {
    final sourceDoc = await _annualPlansCol.doc('$fromYear').get();
    final sourcePlan = sourceDoc.exists && sourceDoc.data() != null
        ? AnnualPlan.fromMap(sourceDoc.data()!, id: sourceDoc.id)
        : DefaultHouseholdSeed.annualPlan(toYear);

    final cloned = sourcePlan.copyWith(
      year: toYear,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _annualPlansCol.doc('$toYear').set(cloned.toMap());
  }

  @override
  Future<void> saveFixedPayment(FixedPayment payment) async {
    await _fixedPaymentsCol.doc(payment.id).set(payment.toMap());
  }

  @override
  Future<void> deleteFixedPayment(String fixedPaymentId) async {
    await _fixedPaymentsCol.doc(fixedPaymentId).update({'active': false});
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

    final tx = Transaction(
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

    final batch = _firestore.batch();
    batch.set(_transactionsCol.doc(txId), tx.toMap());
    batch.set(_fixedStatusesCol.doc(statusId), status.toMap());
    await batch.commit();
  }

  @override
  Future<void> unmarkFixedPaymentPaid(FixedPaymentStatus status) async {
    final batch = _firestore.batch();
    batch.delete(_fixedStatusesCol.doc(status.id));
    if (status.transactionId != null && status.transactionId!.isNotEmpty) {
      batch.delete(_transactionsCol.doc(status.transactionId!));
    }
    await batch.commit();
  }

  @override
  Future<void> saveOneTimePurchase(OneTimePurchase purchase) async {
    await _oneTimeCol.doc(purchase.id).set(purchase.toMap());
  }

  @override
  Future<void> deleteOneTimePurchase(String purchaseId) async {
    await _oneTimeCol.doc(purchaseId).delete();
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

    final tx = Transaction(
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
    );

    final updatedPurchase = purchase.copyWith(
      actualAmount: actualAmount,
      status: PurchaseStatus.executed,
      executedAt: nowMillis,
      executedBy: executedBy,
      transactionId: txId,
    );

    final batch = _firestore.batch();
    batch.set(_transactionsCol.doc(txId), tx.toMap());
    batch.set(_oneTimeCol.doc(purchase.id), updatedPurchase.toMap());
    await batch.commit();
  }

  @override
  Future<void> saveSavingsGoal(SavingsGoal goal) async {
    await _goalsCol.doc(goal.id).set(goal.toMap());
  }

  @override
  Future<void> deleteSavingsGoal(String goalId) async {
    await _goalsCol.doc(goalId).update({'active': false});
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

    final contrib = GoalContribution(
      id: contribId,
      goalId: goal.id,
      amount: amount,
      dateEpochMillis: nowMillis,
      recordedBy: recordedBy,
      note: note,
      transactionId: txId,
    );

    final tx = Transaction(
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
    );

    final batch = _firestore.batch();
    batch.set(
      _goalsCol.doc(goal.id).collection('contributions').doc(contribId),
      contrib.toMap(),
    );
    batch.update(_goalsCol.doc(goal.id), {
      'currentAmount': fs.FieldValue.increment(amount),
    });
    batch.set(_transactionsCol.doc(txId), tx.toMap());
    await batch.commit();
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    await _transactionsCol.doc(transaction.id).set(transaction.toMap());
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    await _transactionsCol.doc(transactionId).delete();
  }
}
