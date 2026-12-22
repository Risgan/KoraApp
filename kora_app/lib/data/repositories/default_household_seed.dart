import '../../core/constants/app_constants.dart';
import '../../domain/models/models.dart';

abstract final class DefaultHouseholdSeed {
  static HouseholdProfile household() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return HouseholdProfile(
      id: AppConstants.householdId,
      name: AppConstants.defaultHouseholdName,
      currency: AppConstants.defaultCurrency,
      members: const ['john_rueda', 'laura_celemin'],
      createdAt: now,
      updatedAt: now,
    );
  }

  static List<Category> categories() => const [
        Category(
          id: 'alimentacion',
          name: 'Alimentación',
          iconName: 'restaurant',
          colorHex: 0xFF10B981,
          keywords: [
            'almuerzo',
            'desayuno',
            'cena',
            'comida',
            'mercado',
            'supermercado',
            'd1',
            'ara',
            'exito',
            'jumbo',
            'cafe',
            'tinto',
            'panaderia',
            'pan',
            'restaurante',
            'domicilio',
            'rappi',
            'frutas',
            'verduras',
            'carne',
            'helado',
            'pizza',
            'hamburguesa',
            'empanada',
          ],
          isDefault: true,
          sortOrder: 1,
        ),
        Category(
          id: 'vivienda',
          name: 'Vivienda',
          iconName: 'home',
          colorHex: 0xFF0F766E,
          keywords: [
            'arriendo',
            'alquiler',
            'administracion',
            'hipoteca',
            'cuota apto',
            'apartamento',
          ],
          isDefault: true,
          sortOrder: 2,
        ),
        Category(
          id: 'servicios',
          name: 'Servicios',
          iconName: 'bolt',
          colorHex: 0xFF0284C7,
          keywords: [
            'luz',
            'energia',
            'agua',
            'acueducto',
            'gas',
            'internet',
            'wifi',
            'celular',
            'plan',
            'claro',
            'movistar',
            'tigo',
            'netflix',
            'spotify',
          ],
          isDefault: true,
          sortOrder: 3,
        ),
        Category(
          id: 'transporte',
          name: 'Transporte',
          iconName: 'directions_car',
          colorHex: 0xFF2563EB,
          keywords: [
            'uber',
            'didi',
            'indriver',
            'taxi',
            'bus',
            'transmilenio',
            'mio',
            'metro',
            'gasolina',
            'tanqueo',
            'parqueadero',
            'peaje',
            'soat',
            'llantas',
            'lavadero',
          ],
          isDefault: true,
          sortOrder: 4,
        ),
        Category(
          id: 'salud',
          name: 'Salud',
          iconName: 'favorite',
          colorHex: 0xFFEC4899,
          keywords: [
            'drogueria',
            'farmacia',
            'medicina',
            'pastillas',
            'medico',
            'cita',
            'eps',
            'odontologo',
            'gimnasio',
            'gym',
          ],
          isDefault: true,
          sortOrder: 5,
        ),
        Category(
          id: 'ocio',
          name: 'Ocio',
          iconName: 'celebration',
          colorHex: 0xFF6366F1,
          keywords: [
            'cine',
            'pelicula',
            'salida',
            'bar',
            'cerveza',
            'concierto',
            'viaje',
            'paseo',
            'regalo',
          ],
          isDefault: true,
          sortOrder: 6,
        ),
        Category(
          id: 'hogar',
          name: 'Hogar',
          iconName: 'weekend',
          colorHex: 0xFF14B8A6,
          keywords: [
            'aseo',
            'jabon',
            'detergente',
            'ferreteria',
            'mueble',
            'decoracion',
            'ropa',
            'lavanderia',
          ],
          isDefault: true,
          sortOrder: 7,
        ),
        Category(
          id: 'otros',
          name: 'Otros',
          iconName: 'category',
          colorHex: 0xFF64748B,
          keywords: ['varios', 'otro', 'otros'],
          isDefault: true,
          sortOrder: 8,
        ),
      ];

  static AnnualPlan emptyAnnualPlan(int year) {
    return AnnualPlan(
      year: year,
      estimatedMonthlyIncome: 0,
      categoryBudgets: const {},
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  static AnnualPlan annualPlan(int year) {
    return AnnualPlan(
      year: year,
      estimatedMonthlyIncome: 6800000,
      categoryBudgets: const {
        'vivienda': 1600000,
        'alimentacion': 1400000,
        'servicios': 450000,
        'transporte': 550000,
        'salud': 300000,
        'hogar': 350000,
        'ocio': 400000,
        'otros': 250000,
      },
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  static List<FixedPayment> fixedPayments() {
    final now = DateTime.now();
    final baseMillis = now.millisecondsSinceEpoch;
    final day1 = (now.day + 1).clamp(1, 28);
    final day4 = (now.day + 4).clamp(1, 28);
    return [
      FixedPayment(
        id: 'fp_arriendo',
        name: 'Arriendo',
        estimatedAmount: 1550000,
        dueDay: 5,
        categoryId: 'vivienda',
        createdAt: baseMillis,
      ),
      FixedPayment(
        id: 'fp_luz',
        name: 'Energía / Luz',
        estimatedAmount: 145000,
        dueDay: day1,
        categoryId: 'servicios',
        createdAt: baseMillis,
      ),
      FixedPayment(
        id: 'fp_internet',
        name: 'Internet Fibra',
        estimatedAmount: 90000,
        dueDay: day4,
        categoryId: 'servicios',
        createdAt: baseMillis,
      ),
      FixedPayment(
        id: 'fp_agua',
        name: 'Agua y Gas',
        estimatedAmount: 110000,
        dueDay: 20,
        categoryId: 'servicios',
        createdAt: baseMillis,
      ),
      FixedPayment(
        id: 'fp_celular',
        name: 'Planes Celular',
        estimatedAmount: 85000,
        dueDay: 25,
        categoryId: 'servicios',
        createdAt: baseMillis,
      ),
    ];
  }

  static List<OneTimePurchase> oneTimePurchases(int year) => [
        OneTimePurchase(
          id: 'otp_soat',
          year: year,
          month: 6,
          name: 'SOAT y Revisión',
          estimatedAmount: 680000,
          categoryId: 'transporte',
          notes: 'Renovación anual',
        ),
        OneTimePurchase(
          id: 'otp_aniversario',
          year: year,
          month: 8,
          name: 'Cena Aniversario',
          estimatedAmount: 280000,
          categoryId: 'ocio',
        ),
        OneTimePurchase(
          id: 'otp_llantas',
          year: year,
          month: 10,
          name: 'Cambio de Llantas',
          estimatedAmount: 1200000,
          categoryId: 'transporte',
        ),
      ];

  static List<SavingsGoal> savingsGoals() {
    final now = DateTime.now();
    return [
      SavingsGoal(
        id: 'goal_vacaciones',
        name: 'Vacaciones Diciembre',
        iconName: 'beach_access',
        colorHex: 0xFF2563EB,
        targetAmount: 5000000,
        currentAmount: 2800000,
        targetDateEpochMillis:
            DateTime(now.year, 12, 15).millisecondsSinceEpoch,
        type: GoalType.vacation,
        createdAt: now.millisecondsSinceEpoch,
      ),
      SavingsGoal(
        id: 'goal_emergencia',
        name: 'Fondo de Emergencia',
        iconName: 'shield',
        colorHex: 0xFF0F766E,
        targetAmount: 8000000,
        currentAmount: 3600000,
        targetDateEpochMillis:
            DateTime(now.year + 1, 6, 30).millisecondsSinceEpoch,
        type: GoalType.emergency,
        createdAt: now.millisecondsSinceEpoch,
      ),
      SavingsGoal(
        id: 'goal_tv',
        name: 'TV Nueva Sala',
        iconName: 'tv',
        colorHex: 0xFF0284C7,
        targetAmount: 2400000,
        currentAmount: 1100000,
        targetDateEpochMillis:
            DateTime(now.year, 11, 20).millisecondsSinceEpoch,
        type: GoalType.purchase,
        createdAt: now.millisecondsSinceEpoch,
      ),
    ];
  }

  static List<GoalContribution> initialContributions() {
    final now = DateTime.now();
    return [
      GoalContribution(
        id: 'gc_1',
        goalId: 'goal_vacaciones',
        amount: 300000,
        dateEpochMillis:
            now.subtract(const Duration(days: 6)).millisecondsSinceEpoch,
        recordedBy: MemberProfile.lauraCelemin.id,
        note: 'Aporte quincena',
      ),
      GoalContribution(
        id: 'gc_2',
        goalId: 'goal_emergencia',
        amount: 400000,
        dateEpochMillis:
            now.subtract(const Duration(days: 10)).millisecondsSinceEpoch,
        recordedBy: MemberProfile.johnRueda.id,
        note: 'Ahorro mensual',
      ),
    ];
  }

  static List<Transaction> initialTransactions() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 12, 30);
    final yesterday = today.subtract(const Duration(days: 1));
    final threeDaysAgo = today.subtract(const Duration(days: 3));
    final fiveDaysAgo = today.subtract(const Duration(days: 5));

    Transaction mk({
      required String id,
      required String type,
      required int amount,
      required String categoryId,
      required String description,
      required DateTime dt,
      required String by,
      String? chatText,
      String? refId,
    }) {
      return Transaction(
        id: id,
        type: type,
        amount: amount,
        categoryId: categoryId,
        description: description,
        dateEpochMillis: dt.millisecondsSinceEpoch,
        year: dt.year,
        month: dt.month,
        day: dt.day,
        recordedBy: by,
        originalChatText: chatText,
        referenceId: refId,
        createdAt: dt.millisecondsSinceEpoch,
      );
    }

    return [
      mk(
        id: 'tx_1',
        type: TransactionType.expense,
        amount: 24000,
        categoryId: 'alimentacion',
        description: 'Almuerzo corrientazo',
        dt: today,
        by: MemberProfile.lauraCelemin.id,
        chatText: 'almuerzo 24mil',
      ),
      mk(
        id: 'tx_2',
        type: TransactionType.expense,
        amount: 14500,
        categoryId: 'transporte',
        description: 'Uber oficina',
        dt: yesterday,
        by: MemberProfile.johnRueda.id,
        chatText: 'uber 14.5k ayer',
      ),
      mk(
        id: 'tx_3',
        type: TransactionType.expense,
        amount: 215000,
        categoryId: 'alimentacion',
        description: 'Mercado D1 semanal',
        dt: threeDaysAgo,
        by: MemberProfile.johnRueda.id,
        chatText: 'mercado d1 215mil',
      ),
      mk(
        id: 'tx_4',
        type: TransactionType.fixedPayment,
        amount: 1550000,
        categoryId: 'vivienda',
        description: 'Arriendo',
        dt: fiveDaysAgo,
        by: MemberProfile.johnRueda.id,
        refId: 'fp_arriendo',
      ),
      mk(
        id: 'tx_5',
        type: TransactionType.savings,
        amount: 300000,
        categoryId: 'otros',
        description: 'Ahorro Vacaciones Diciembre',
        dt: fiveDaysAgo,
        by: MemberProfile.lauraCelemin.id,
        chatText: 'ahorro vacaciones 300mil',
        refId: 'goal_vacaciones',
      ),
    ];
  }

  static List<FixedPaymentStatus> initialFixedStatuses() {
    final now = DateTime.now();
    return [
      FixedPaymentStatus(
        id: FixedPaymentStatus.buildId(now.year, now.month, 'fp_arriendo'),
        fixedPaymentId: 'fp_arriendo',
        year: now.year,
        month: now.month,
        paid: true,
        actualAmount: 1550000,
        paidAt: now.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
        paidBy: MemberProfile.johnRueda.id,
        transactionId: 'tx_4',
      ),
    ];
  }
}
