# 🏗️ Arquitectura Técnica — Kora (Flutter Android + Firebase)

> **Documento de referencia técnica para el equipo Dev y QA.**
> Alineado con [DEFINICION_PROYECTO.md](file:///c:/Proyectos/Presupuesto/DEFINICION_PROYECTO.md) y [firestore.rules](file:///c:/Proyectos/Presupuesto/firestore.rules).
> Objetivo: app móvil nativa Android en **Flutter** 100% gratuita (\$0 USD, Plan Spark de Firebase), offline-first, sincronizada en tiempo real entre dos **Samsung Galaxy A35** (**John Rueda** y **Laura Celemín**).

---

## 1. Stack Técnico y Versiones Exactas

Verificado contra el entorno local (**Flutter 3.24.0**, **Dart 3.5.0**, **OpenJDK 17.0.21**, **Android SDK 35**).

### 1.1. Entorno y Build Android

| Componente | Versión Exacta | Motivo |
| :--- | :--- | :--- |
| **Flutter SDK** | `3.24.0` (Channel stable) | Instalado y verificado localmente. |
| **Dart SDK** | `3.5.0` (`sdk: '>=3.5.0 <4.0.0'`) | Soporta `sealed class`, pattern matching y `switch` exhaustivo para `ChatExpenseParser`. |
| **JDK** | OpenJDK `17` | Compatible con Gradle 8.x y Android SDK 35. |
| **Android SDK** | `compileSdk = 35`, `targetSdk = 35`, `minSdk = 26` | Cubre holgadamente Samsung Galaxy A35 (Android 14/15) y soporte moderno de notificaciones. |
| **Application ID** | `com.kora.app` | Identificador único para Firebase Console y el `.apk`. |
| **Google Services Plugin** | `com.google.gms.google-services` `4.4.2` | Aplicado condicionalmente en `android/app/build.gradle` solo si existe `google-services.json`. |

### 1.2. Dependencias `pubspec.yaml` (Sin code-gen pesado)

Elegimos **`provider` (`ChangeNotifier`)** y modelos inmutables manuales en lugar de Riverpod/Freezed/build_runner para mantener compilaciones rápidas, cero archivos generados y máxima claridad.

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # Firebase (Plan Spark $0)
  firebase_core: ^3.6.0
  cloud_firestore: ^5.4.4
  firebase_auth: ^5.3.1

  # Estado y Persistencia Local
  provider: ^6.1.2
  shared_preferences: ^2.3.2

  # UI, Gráficos y Formato COP
  fl_chart: ^0.69.0
  intl: ^0.19.0
  google_fonts: ^6.2.1

  # Exportación CSV y Recordatorios Locales
  path_provider: ^2.1.4
  share_plus: ^10.0.2
  flutter_local_notifications: ^17.2.3
  timezone: ^0.9.4
  uuid: ^4.5.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
```

> **Nota sobre `google-services.json` en Android Gradle:** En `kora_app/android/app/build.gradle`, el plugin `com.google.gms.google-services` se aplicará **condicionalmente** (`if (file("google-services.json").exists()) { apply plugin: 'com.google.gms.google-services' }`). Así el equipo Dev y QA pueden compilar el `.apk` y probar la app completa en **Modo Local / Demo** antes de crear el proyecto en Firebase Console.

---

## 2. Arquitectura General (Clean Layers + Provider + Repository)

```mermaid
flowchart TB
    subgraph UI["Presentation Layer (Flutter Material 3 + Provider)"]
        Screens["8 Pantallas (Profile, Home, Plan, Chat, Goals, Metrics, Detail, Settings)"]
        Providers["ChangeNotifier Providers (HouseholdProvider, PlanProvider, ChatProvider, GoalsProvider, MetricsProvider)"]
    end

    subgraph Domain["Domain Layer (Dart Puro - Sin Flutter ni Firebase)"]
        Models["Modelos Inmutables (int COP, epochMillis)"]
        Parser["ChatExpenseParser (Motor NLP Local)"]
        Services["MetricsCalculator, GoalQuotaCalculator, CsvExporter"]
    end

    subgraph Data["Data Layer"]
        RepoIf["abstract interface class KoraRepository"]
        FirestoreRepo["FirestoreKoraRepository (Tiempo Real + Offline Cache)"]
        LocalRepo["LocalDemoKoraRepository (Fallback + SharedPreferences)"]
        Prefs["UserPreferencesService (Perfil activo + Ajustes)"]
        Notifs["LocalReminderService (Recordatorios 2 días antes)"]
    end

    Screens --> Providers
    Providers --> Services
    Providers --> Parser
    Providers --> RepoIf
    Providers --> Prefs
    RepoIf -.-> FirestoreRepo
    RepoIf -.-> LocalRepo
    Notifs --> RepoIf
```

### Principios clave
1. **Dominio 100% puro en Dart:** Los modelos y el `ChatExpenseParser` no importan `cloud_firestore` ni `flutter`, permitiendo pruebas unitarias ultrarrápidas con `flutter test`.
2. **Montos en COP como `int`:** En Dart (VM Android 64-bit), `int` es un entero con signo de 64 bits (equivalente a `Long`), eliminando errores de punto flotante (`double`) en sumas y presupuestos.
3. **Resolución de colisión con `cloud_firestore`:** El modelo de dominio se llama `Transaction`; en `FirestoreKoraRepository` se importa Firestore con alias (`import 'package:cloud_firestore/cloud_firestore.dart' as fs;`) para evitar conflictos con `fs.Transaction`.

---

## 3. Ubicación del Proyecto y Estructura de Carpetas

El proyecto Flutter vivirá en **`c:\Proyectos\Presupuesto\kora_app\`** para mantener los documentos de diseño (`DEFINICION_PROYECTO.md`, `ARQUITECTURA.md`) y `firestore.rules` limpios en la raíz del workspace.

```text
c:\Proyectos\Presupuesto\
├── DEFINICION_PROYECTO.md
├── ARQUITECTURA.md
├── firestore.rules
└── kora_app/                           # Proyecto Flutter principal
    ├── pubspec.yaml
    ├── android/app/google-services.json # (Opcional en dev; requerido para sync Firebase)
    ├── test/
    │   ├── domain/parser/chat_expense_parser_test.dart
    │   └── domain/services/metrics_calculator_test.dart
    └── lib/
        ├── main.dart                   # Bootstrapping: detecta Firebase o activa Modo Local
        ├── app.dart                    # MaterialApp (Material 3, es_CO, MultiProvider)
        │
        ├── core/
        │   ├── constants/
        │   │   └── app_constants.dart  # householdId = 'kora_hogar', colores, íconos
        │   ├── theme/
        │   │   └── kora_theme.dart     # Paleta cálida Light & Dark Material 3
        │   └── utils/
        │       ├── currency_formatter.dart # Formato COP ($ 20.000)
        │       └── date_utils.dart         # Helpers de fechas en español CO
        │
        ├── domain/
        │   ├── models/
        │   │   ├── member_profile.dart
        │   │   ├── household_profile.dart
        │   │   ├── category.dart
        │   │   ├── annual_plan.dart
        │   │   ├── fixed_payment.dart          # FixedPayment + FixedPaymentStatus
        │   │   ├── one_time_purchase.dart
        │   │   ├── savings_goal.dart           # SavingsGoal + GoalContribution
        │   │   └── transaction.dart            # Transaction + TransactionType
        │   ├── parser/
        │   │   ├── chat_expense_parser.dart    # Orquestador local (5 fases)
        │   │   ├── amount_extractor.dart       # Reglas COP (20mil, 14.5k, 150.000, 1.2m)
        │   │   ├── date_extractor.dart         # Reglas (hoy, ayer, antier, días, dd/MM)
        │   │   ├── parsed_chat_intent.dart     # sealed class ParsedChatIntent
        │   │   └── default_keyword_dictionary.dart
        │   └── services/
        │       ├── metrics_calculator.dart     # Métricas Día / Mes (semáforo) / Año
        │       ├── goal_quota_calculator.dart  # Cuota mensual sugerida automática
        │       └── csv_exporter.dart           # Exportación UTF-8 BOM para Excel/Sheets
        │
        ├── data/
        │   ├── preferences/
        │   │   └── user_preferences_service.dart # SharedPreferences (perfil, año, alertas)
        │   ├── notifications/
        │   │   └── local_reminder_service.dart   # Notificaciones locales 2 días antes
        │   └── repositories/
        │       ├── kora_repository.dart          # Interfaz abstracta única
        │       ├── firestore_kora_repository.dart# Implementación real Firestore + Auth Anónimo
        │       ├── local_demo_kora_repository.dart # Fallback local persistido en SharedPreferences
        │       └── default_household_seed.dart   # Semilla inicial de categorías y demo 2026
        │
        └── presentation/
            ├── providers/
            │   ├── app_session_provider.dart     # Perfil activo (JR/LC), año seleccionado, modo sync
            │   ├── household_data_provider.dart  # Suscripción a Streams del repositorio
            │   └── chat_provider.dart            # Estado del chat y tarjeta de confirmación
            ├── widgets/
            │   ├── member_avatar.dart            # Chip/Avatar JR o LC
            │   ├── traffic_light_bar.dart        # Verde <80%, Amarillo 80-100%, Rojo >100%
            │   └── charts/                       # DonutChart, DailyBarChart, AnnualChart (fl_chart)
            └── screens/
                ├── main_shell_screen.dart        # NavigationBar de 5 pestañas (Chat en el centro)
                ├── profile_selector_screen.dart  # 1. Selector John Rueda / Laura Celemín
                ├── home_screen.dart              # 2. Inicio (Dashboard del mes)
                ├── annual_plan_screen.dart       # 3. Plan Anual (Fijos / Presupuesto / 1 Vez)
                ├── chat_screen.dart              # 4. Chat Rápido (Registro Inteligente)
                ├── goals_screen.dart             # 5. Metas y Ahorros
                ├── metrics_screen.dart           # 6. Métricas (Día / Mes / Año + CSV)
                ├── transaction_detail_screen.dart# 7. Detalle / Edición de Movimiento
                └── settings_screen.dart          # 8. Ajustes del Hogar y Diccionario
```

---

## 4. Esquema de Firebase Firestore y Modelos Dart

### 4.1. Jerarquía en Firestore (`households/kora_hogar`)

```text
households/kora_hogar                                   (HouseholdProfile)
 ├── categories/{categoryId}                            (Category)
 ├── annualPlans/{year}                                 (AnnualPlan, ej. docId = "2026")
 ├── fixedPayments/{fixedId}                            (FixedPayment)
 ├── fixedPaymentStatuses/{year}_{MM}_{fixedId}         (FixedPaymentStatus)
 ├── oneTimePurchases/{itemId}                          (OneTimePurchase)
 ├── savingsGoals/{goalId}                              (SavingsGoal)
 │    └── contributions/{contribId}                     (GoalContribution)
 └── transactions/{txId}                                (Transaction)
```

> **Optimización Plan Spark:** Guardar `fixedPaymentStatuses` como subcolección directa con ID determinístico `${year}_${MM}_${fixedId}` permite consultar el checklist completo de un mes en **1 sola query** (`where('year', isEqualTo: year).where('month', isEqualTo: month)`), minimizando lecturas diarias en el plan gratuito.

### 4.2. Modelos Dart Inmutables (`lib/domain/models/`)

Todos los campos coinciden 1 a 1 con las validaciones de [firestore.rules](file:///c:/Proyectos/Presupuesto/firestore.rules). Cada modelo implementa `toMap()`, `fromMap()` y `copyWith()`.

```dart
enum MemberProfile {
  johnRueda(id: 'john_rueda', displayName: 'John Rueda', initials: 'JR'),
  lauraCelemin(id: 'laura_celemin', displayName: 'Laura Celemín', initials: 'LC');

  const MemberProfile({
    required this.id,
    required this.displayName,
    required this.initials,
  });

  final String id;
  final String displayName;
  final String initials;

  static MemberProfile? fromId(String? id) {
    for (final m in values) {
      if (m.id == id) return m;
    }
    return null;
  }
}

class HouseholdProfile {
  const HouseholdProfile({
    this.id = 'kora_hogar',
    this.name = 'Hogar Forero Celemín',
    this.currency = 'COP',
    this.members = const ['john_rueda', 'laura_celemin'],
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  final String id;
  final String name;
  final String currency;
  final List<String> members;
  final int createdAt; // Epoch millis
  final int updatedAt; // Epoch millis

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'currency': currency,
        'members': members,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory HouseholdProfile.fromMap(Map<String, dynamic> map, {String? id}) {
    return HouseholdProfile(
      id: id ?? (map['id'] as String? ?? 'kora_hogar'),
      name: map['name'] as String? ?? 'Hogar Forero Celemín',
      currency: map['currency'] as String? ?? 'COP',
      members: List<String>.from(map['members'] ?? const ['john_rueda', 'laura_celemin']),
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class Category {
  const Category({
    required this.id,
    required this.name,
    this.iconName = 'category',
    this.colorHex = 0xFF4CAF50,
    this.keywords = const [],
    this.isDefault = false,
    this.sortOrder = 0,
    this.active = true,
  });

  final String id;
  final String name;
  final String iconName;
  final int colorHex;
  final List<String> keywords;
  final bool isDefault;
  final int sortOrder;
  final bool active;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconName': iconName,
        'colorHex': colorHex,
        'keywords': keywords,
        'isDefault': isDefault,
        'sortOrder': sortOrder,
        'active': active,
      };

  factory Category.fromMap(Map<String, dynamic> map, {String? id}) => Category(
        id: id ?? (map['id'] as String? ?? ''),
        name: map['name'] as String? ?? '',
        iconName: map['iconName'] as String? ?? 'category',
        colorHex: (map['colorHex'] as num?)?.toInt() ?? 0xFF4CAF50,
        keywords: List<String>.from(map['keywords'] ?? const []),
        isDefault: map['isDefault'] as bool? ?? false,
        sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
        active: map['active'] as bool? ?? true,
      );
}

class AnnualPlan {
  const AnnualPlan({
    required this.year,
    this.estimatedMonthlyIncome = 0,
    this.categoryBudgets = const {},
    this.updatedAt = 0,
  });

  final int year; // docId = '$year' (ej. '2026')
  final int estimatedMonthlyIncome; // COP
  final Map<String, int> categoryBudgets; // categoryId -> tope mensual COP
  final int updatedAt;

  Map<String, dynamic> toMap() => {
        'year': year,
        'estimatedMonthlyIncome': estimatedMonthlyIncome,
        'categoryBudgets': categoryBudgets,
        'updatedAt': updatedAt,
      };

  factory AnnualPlan.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawBudgets = Map<String, dynamic>.from(map['categoryBudgets'] ?? const {});
    return AnnualPlan(
      year: (map['year'] as num?)?.toInt() ?? int.tryParse(id ?? '') ?? 2026,
      estimatedMonthlyIncome: (map['estimatedMonthlyIncome'] as num?)?.toInt() ?? 0,
      categoryBudgets: rawBudgets.map((k, v) => MapEntry(k, (v as num).toInt())),
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }
}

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
  final int estimatedAmount; // COP
  final int dueDay; // 1..31
  final String categoryId;
  final int reminderDaysBefore;
  final bool active;
  final int createdAt;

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

  factory FixedPayment.fromMap(Map<String, dynamic> map, {String? id}) => FixedPayment(
        id: id ?? (map['id'] as String? ?? ''),
        name: map['name'] as String? ?? '',
        estimatedAmount: (map['estimatedAmount'] as num?)?.toInt() ?? 0,
        dueDay: (map['dueDay'] as num?)?.toInt() ?? 1,
        categoryId: map['categoryId'] as String? ?? '',
        reminderDaysBefore: (map['reminderDaysBefore'] as num?)?.toInt() ?? 2,
        active: map['active'] as bool? ?? true,
        createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
      );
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

  /// ID determinístico: '${year}_${month.toString().padLeft(2, '0')}_$fixedPaymentId'
  final String id;
  final String fixedPaymentId;
  final int year;
  final int month; // 1..12
  final bool paid;
  final int actualAmount; // COP
  final int? paidAt; // Epoch millis
  final String? paidBy; // 'john_rueda' | 'laura_celemin'
  final String? transactionId;

  static String buildId(int year, int month, String fixedPaymentId) =>
      '${year}_${month.toString().padLeft(2, '0')}_$fixedPaymentId';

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

  factory FixedPaymentStatus.fromMap(Map<String, dynamic> map, {String? id}) =>
      FixedPaymentStatus(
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
  final int month; // 1..12
  final String name;
  final int estimatedAmount; // COP
  final int? actualAmount;
  final String status; // 'PENDING' | 'EXECUTED'
  final String categoryId;
  final int? executedAt;
  final String? executedBy;
  final String? transactionId;
  final String notes;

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

  factory OneTimePurchase.fromMap(Map<String, dynamic> map, {String? id}) =>
      OneTimePurchase(
        id: id ?? (map['id'] as String? ?? ''),
        year: (map['year'] as num?)?.toInt() ?? 2026,
        month: (map['month'] as num?)?.toInt() ?? 1,
        name: map['name'] as String? ?? '',
        estimatedAmount: (map['estimatedAmount'] as num?)?.toInt() ?? 0,
        actualAmount: (map['actualAmount'] as num?)?.toInt(),
        status: map['status'] as String? ?? PurchaseStatus.pending,
        categoryId: map['categoryId'] as String? ?? '',
        executedAt: (map['executedAt'] as num?)?.toInt(),
        executedBy: map['executedBy'] as String?,
        transactionId: map['transactionId'] as String?,
        notes: map['notes'] as String? ?? '',
      );
}

abstract final class GoalType {
  static const travel = 'TRAVEL';
  static const vacation = 'VACATION';
  static const purchase = 'PURCHASE';
  static const emergency = 'EMERGENCY';
  static const other = 'OTHER';
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    this.iconName = 'savings',
    this.colorHex = 0xFF009688,
    required this.targetAmount,
    this.currentAmount = 0,
    this.targetDateEpochMillis,
    this.type = GoalType.other,
    this.active = true,
    this.createdAt = 0,
  });

  final String id;
  final String name;
  final String iconName;
  final int colorHex;
  final int targetAmount; // COP
  final int currentAmount; // COP
  final int? targetDateEpochMillis;
  final String type;
  final bool active;
  final int createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconName': iconName,
        'colorHex': colorHex,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'targetDateEpochMillis': targetDateEpochMillis,
        'type': type,
        'active': active,
        'createdAt': createdAt,
      };

  factory SavingsGoal.fromMap(Map<String, dynamic> map, {String? id}) => SavingsGoal(
        id: id ?? (map['id'] as String? ?? ''),
        name: map['name'] as String? ?? '',
        iconName: map['iconName'] as String? ?? 'savings',
        colorHex: (map['colorHex'] as num?)?.toInt() ?? 0xFF009688,
        targetAmount: (map['targetAmount'] as num?)?.toInt() ?? 0,
        currentAmount: (map['currentAmount'] as num?)?.toInt() ?? 0,
        targetDateEpochMillis: (map['targetDateEpochMillis'] as num?)?.toInt(),
        type: map['type'] as String? ?? GoalType.other,
        active: map['active'] as bool? ?? true,
        createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
      );
}

class GoalContribution {
  const GoalContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.dateEpochMillis,
    required this.recordedBy,
    this.note = '',
    this.transactionId,
  });

  final String id;
  final String goalId;
  final int amount; // COP
  final int dateEpochMillis;
  final String recordedBy; // 'john_rueda' | 'laura_celemin'
  final String note;
  final String? transactionId;

  Map<String, dynamic> toMap() => {
        'id': id,
        'goalId': goalId,
        'amount': amount,
        'dateEpochMillis': dateEpochMillis,
        'recordedBy': recordedBy,
        'note': note,
        'transactionId': transactionId,
      };

  factory GoalContribution.fromMap(Map<String, dynamic> map, {String? id}) =>
      GoalContribution(
        id: id ?? (map['id'] as String? ?? ''),
        goalId: map['goalId'] as String? ?? '',
        amount: (map['amount'] as num?)?.toInt() ?? 0,
        dateEpochMillis: (map['dateEpochMillis'] as num?)?.toInt() ?? 0,
        recordedBy: map['recordedBy'] as String? ?? '',
        note: map['note'] as String? ?? '',
        transactionId: map['transactionId'] as String?,
      );
}

abstract final class TransactionType {
  static const expense = 'EXPENSE';
  static const income = 'INCOME';
  static const fixedPayment = 'FIXED_PAYMENT';
  static const oneTimePurchase = 'ONE_TIME_PURCHASE';
  static const savings = 'SAVINGS';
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
  final int amount; // Siempre positivo en COP
  final String categoryId;
  final String description;
  final int dateEpochMillis;
  final int year;
  final int month; // 1..12
  final int day; // 1..31
  final String recordedBy; // 'john_rueda' | 'laura_celemin'
  final String? originalChatText;
  final String? referenceId; // fixedPaymentId / oneTimePurchaseId / goalId
  final int createdAt;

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

  factory Transaction.fromMap(Map<String, dynamic> map, {String? id}) => Transaction(
        id: id ?? (map['id'] as String? ?? ''),
        type: map['type'] as String? ?? TransactionType.expense,
        amount: (map['amount'] as num?)?.toInt() ?? 0,
        categoryId: map['categoryId'] as String? ?? '',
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
```

---

## 5. Sincronización en Tiempo Real, Offline y Fallback Local

### 5.1. Detección Automática en `main.dart`
```dart
bool firebaseReady = false;
try {
  await Firebase.initializeApp();
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
  FirebaseFirestore.instance.settings = const fs.Settings(
    persistenceEnabled: true,
    cacheSizeBytes: fs.Settings.CACHE_SIZE_UNLIMITED,
  );
  firebaseReady = true;
} catch (_) {
  // Sin google-services.json aún: arranca en Modo Local/Demo sin crashear
  firebaseReady = false;
}

final KoraRepository repository = firebaseReady
    ? FirestoreKoraRepository(FirebaseFirestore.instance)
    : await LocalDemoKoraRepository.create(prefs);
```

### 5.2. Modo Firebase (`FirestoreKoraRepository`)
* **Auth Anónimo silencioso:** Protege las reglas de `firestore.rules` sin pedir contraseñas ni pantallas de login.
* **Tiempo real:** Cada colección expone un `Stream<List<T>>` vía `.snapshots()`. Un gasto registrado en el Samsung A35 de Laura aparece al instante en el de John.
* **Offline-first:** Con `persistenceEnabled: true` y `CACHE_SIZE_UNLIMITED`, ambos pueden anotar gastos en el supermercado o viajando sin señal; Firestore sincroniza automáticamente al reconectar.
* **Operaciones atómicas (`WriteBatch`):**
  * **Marcar pago fijo:** escribe `FixedPaymentStatus` + crea `Transaction(type: fixedPayment)`.
  * **Aportar a meta:** crea `GoalContribution` + incrementa `SavingsGoal.currentAmount` con `fs.FieldValue.increment(amount)` + crea `Transaction(type: savings)`.
  * **Ejecutar compra 1 sola vez:** actualiza `OneTimePurchase` a `EXECUTED` + crea `Transaction(type: oneTimePurchase)`.

### 5.3. Modo Fallback Local (`LocalDemoKoraRepository`)
* Si `android/app/google-services.json` aún no se ha agregado, la app funciona al 100% con `LocalDemoKoraRepository`:
  * Carga datos semilla realistas de `2026` en COP (categorías, pagos fijos, 2 metas de ahorro y movimientos de ejemplo).
  * **Persiste los cambios en `SharedPreferences` (JSON)** para que el usuario pueda instalar el `.apk` en su Samsung A35, registrar gastos reales por el chat, cerrar la app y seguir viendo sus datos.
  * Emite actualizaciones reactivas mediante `StreamController.broadcast()` imitando el comportamiento en tiempo real de Firestore.
  * Muestra un indicador discreto en Ajustes: *"Modo local (sin nube) — agrega `google-services.json` para sincronizar entre ambos celulares"*.

---

## 6. Arquitectura del Motor Local `ChatExpenseParser`

Motor 100% offline en Dart puro, determinístico, sin APIs pagas y con respuesta `< 5 ms`.

### 6.1. Pipeline de 5 Fases

```mermaid
flowchart LR
    In["Texto crudo\n'uber 14.5k ayer'"] --> N["1. Normalización\n(minúsculas, sin tildes)"]
    N --> D["2. DateExtractor\n(hoy/ayer/antier/dd-MM)"]
    D --> A["3. AmountExtractor\n(Regex montos COP)"]
    A --> I["4. Clasificador de Intención\n(Ahorro / Fijo / Ingreso / Gasto)"]
    I --> C["5. Matcher de Categoría\n(Diccionario + Aprendizaje)"]
    C --> Out["ParsedChatIntent\n(Tarjeta confirmación 1 toque)"]
```

> **Orden clave:** `DateExtractor` corre antes que `AmountExtractor` para consumir fechas como `"15/03"` y evitar que los números de fecha se confundan con un monto.

### 6.2. Reglas de Extracción de Montos COP (`AmountExtractor`)

| Entrada de ejemplo | Regex (sobre texto normalizado) | Resultado (`int` COP) |
| :--- | :--- | :--- |
| `"20mil"`, `"20 mil"`, `"20.5mil"`, `"20,5 mil"` | `(\d+(?:[.,]\d+)?)\s*mil\b` | `20000`, `20500` |
| `"14.5k"`, `"14,5k"`, `"35k"` | `(\d+(?:[.,]\d+)?)\s*k\b` | `14500`, `35000` |
| `"1.2m"`, `"2millones"`, `"1,5 millones"` | `(\d+(?:[.,]\d+)?)\s*(?:m\b\|millon(?:es)?)` | `1200000`, `2000000` |
| `"$185.000"`, `"185.000"`, `"1.250.000"` | `\$?\s*(\d{1,3}(?:\.\d{3})+)` | `185000`, `1250000` |
| `"185000"`, `"25000"` | `\$?\s*(\d{3,9})\b` | `185000`, `25000` |

### 6.3. Reglas de Fechas (`DateExtractor`)
* `"hoy"` o sin fecha → `DateTime.now()`
* `"ayer"` → hoy - 1 día
* `"antier"` / `"anteayer"` → hoy - 2 días
* Días de la semana (`"lunes"`..`"domingo"`) → ocurrencia más reciente hacia atrás.
* Fecha explícita `dd/MM` o `dd/MM/yyyy` → fecha exacta.

### 6.4. Detección de Intención y Aprendizaje del Diccionario
1. **Ahorro / Meta (`SavingsContributionIntent`):** disparadores (`"ahorro"`, `"ahorre"`, `"meta"`, `"aporte"`, `"alcancia"`) o coincidencia con el nombre normalizado de una `SavingsGoal` activa (ej. `"ahorro vacaciones 300mil"`).
2. **Pago Fijo (`FixedPaymentIntent`):** disparadores (`"pague"`, `"pago"`, `"factura"`, `"recibo"`, `"cuota"`) + coincidencia con un `FixedPayment` activo (ej. `"pague internet 90mil"`).
3. **Ingreso (`IncomeIntent`):** disparadores (`"ingreso"`, `"salario"`, `"nomina"`, `"quincena"`, `"me pagaron"`, `"bono"`, `"prima"`).
4. **Gasto Variable (`ExpenseIntent`):** busca coincidencia en `Category.keywords`; si no encuentra, asigna `"otros"`.
5. **Aprendizaje compartido:** si el usuario toca **`Cambiar categoría`** en la tarjeta de confirmación (ej. `"d1 45mil"` → *Alimentación*), la palabra `"d1"` se agrega automáticamente a `Category.keywords` (`FieldValue.arrayUnion(['d1'])` en Firestore), quedando aprendida para **ambos** celulares.

### 6.5. Contrato de Salida (`ParsedChatIntent` con `sealed class` de Dart 3.5)

```dart
sealed class ParsedChatIntent {
  const ParsedChatIntent({
    required this.rawText,
    required this.amount,
    required this.dateEpochMillis,
    required this.description,
  });

  final String rawText;
  final int amount;
  final int dateEpochMillis;
  final String description;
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
```

---

## 7. Guía Rápida: Conectar Firebase en Flutter (6 pasos, \$0 USD)

Sigue estos pasos una sola vez en [console.firebase.google.com](https://console.firebase.google.com/):

1. **Crear proyecto gratuito (Plan Spark):**
   * Clic en **Agregar proyecto** → Nombre: `Kora Hogar`.
   * Desactiva Google Analytics → **Crear proyecto**.
2. **Registrar la app Android:**
   * Clic en el ícono de **Android**.
   * **Nombre del paquete de Android:** `com.kora.app` *(debe coincidir exactamente con `applicationId` en `kora_app/android/app/build.gradle`)*.
   * **Apodo:** `Kora` → **Registrar app**.
3. **Ubicar `google-services.json`:**
   * Descarga `google-services.json` y guárdalo en:
     `c:\Proyectos\Presupuesto\kora_app\android\app\google-services.json`
4. **Activar Firebase Auth Anónimo:**
   * Menú izquierdo → **Compilación (Build)** → **Authentication** → **Comenzar**.
   * Pestaña **Sign-in method** → habilita **Anónimo** → **Guardar**.
5. **Crear Cloud Firestore:**
   * Menú izquierdo → **Compilación (Build)** → **Firestore Database** → **Crear base de datos**.
   * Elige región (`us-east1` o `southamerica-east1`) → **Iniciar en modo de producción** → **Crear**.
6. **Publicar las reglas de seguridad y compilar el APK:**
   * En Firestore → pestaña **Reglas (Rules)** → pega el contenido de [firestore.rules](file:///c:/Proyectos/Presupuesto/firestore.rules) → **Publicar**.
   * En `c:\Proyectos\Presupuesto\kora_app`, ejecuta `flutter build apk --release` y pasa el `.apk` a ambos **Samsung Galaxy A35**. La app detectará Firebase automáticamente y sincronizará en tiempo real.
