import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_colors.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/models.dart';
import '../providers/kora_provider.dart';
import '../widgets/annual_calendar_tab.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/traffic_light_bar.dart';

class AnnualPlanScreen extends StatefulWidget {
  const AnnualPlanScreen({super.key});

  @override
  State<AnnualPlanScreen> createState() => _AnnualPlanScreenState();
}

class _AnnualPlanScreenState extends State<AnnualPlanScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();

    final year = provider.selectedYear;
    final month = provider.selectedMonth;
    final plan = provider.planForYear(year) ?? AnnualPlan(year: year);
    final margin = plan.estimatedMonthlyIncome - plan.totalMonthlyBudget;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header + Selector de año
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Text('Plan Anual', style: tt.headlineMedium),
                  const Spacer(),
                  Container(
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: () => provider.setSelectedYear(year - 1),
                        ),
                        Text(
                          '$year',
                          style: KoraTheme.tabular(tt.titleSmall)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: () => provider.setSelectedYear(year + 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    tooltip: 'Crear o clonar año',
                    onPressed: () => _showCloneYearDialog(context, provider),
                    icon: const Icon(Icons.copy_all_rounded, size: 20),
                  ),
                ],
              ),
            ),

            // Resumen de Ingreso vs Presupuesto Mensual
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _editMonthlyIncome(context, provider, plan),
                          borderRadius: BorderRadius.circular(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('Ingreso/mes', style: tt.bodySmall),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.edit_rounded,
                                    size: 13,
                                    color: cs.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyFormatter.formatCompact(
                                  plan.estimatedMonthlyIncome,
                                ),
                                style: KoraTheme.tabular(tt.titleMedium)
                                    .copyWith(color: kora.healthy),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Presupuestado', style: tt.bodySmall),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatCompact(
                                plan.totalMonthlyBudget,
                              ),
                              style: KoraTheme.tabular(tt.titleMedium),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Margen libre', style: tt.bodySmall),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatCompact(margin),
                              style: KoraTheme.tabular(tt.titleMedium).copyWith(
                                color: margin >= 0 ? cs.primary : kora.exceeded,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Sub-pestañas: Calendario | Pagos Fijos | Presupuesto | Compras 1 Vez
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(4),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: cs.primary,
                  unselectedLabelColor: cs.onSurfaceVariant,
                  labelStyle: tt.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: tt.labelMedium,
                  tabs: const [
                    Tab(height: 36, text: 'Calendario'),
                    Tab(height: 36, text: 'Pagos Fijos'),
                    Tab(height: 36, text: 'Presupuesto'),
                    Tab(height: 36, text: 'Compras 1 Vez'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Contenido de la sub-pestaña
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  AnnualCalendarTab(
                    year: year,
                    month: month,
                    onMonthChanged: provider.setSelectedMonth,
                  ),
                  _FixedPaymentsTab(year: year, month: month),
                  _BudgetTab(plan: plan, year: year, month: month),
                  _OneTimePurchasesTab(year: year),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editMonthlyIncome(
    BuildContext context,
    KoraProvider provider,
    AnnualPlan plan,
  ) async {
    final ctrl =
        TextEditingController(text: plan.estimatedMonthlyIncome.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ingreso mensual ${plan.year}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            labelText: 'Ingreso mensual proyectado (COP)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(CurrencyFormatter.parseDigits(ctrl.text)),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (value != null) {
      await provider.saveAnnualPlan(
        plan.copyWith(estimatedMonthlyIncome: value),
      );
    }
  }

  Future<void> _showCloneYearDialog(
    BuildContext context,
    KoraProvider provider,
  ) async {
    final nextYear = provider.selectedYear + 1;
    final ctrl = TextEditingController(text: '$nextYear');
    var cloneFromCurrent = true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nuevo Plan Anual'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Año (ej. 2027)'),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Clonar presupuesto de ${provider.selectedYear}'),
                value: cloneFromCurrent,
                onChanged: (v) => setState(() => cloneFromCurrent = v ?? true),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final targetYear = int.tryParse(ctrl.text.trim());
                if (targetYear == null || targetYear < 2020 || targetYear > 2050) {
                  return;
                }
                await provider.createOrCloneYear(
                  targetYear,
                  cloneFromYear: cloneFromCurrent ? provider.selectedYear : null,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Crear plan'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- SUB-PESTAÑA 1: PAGOS FIJOS ---

class _FixedPaymentsTab extends StatelessWidget {
  const _FixedPaymentsTab({required this.year, required this.month});

  final int year;
  final int month;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();

    final fixed = provider.fixedPayments;
    final paidCount = fixed
        .where((f) => provider.statusForFixedPayment(f.id)?.paid == true)
        .length;

    // Pendientes primero, luego pagados
    final sorted = [...fixed]..sort((a, b) {
        final aPaid = provider.statusForFixedPayment(a.id)?.paid == true ? 1 : 0;
        final bPaid = provider.statusForFixedPayment(b.id)?.paid == true ? 1 : 0;
        if (aPaid != bPaid) return aPaid.compareTo(bPaid);
        return a.dueDay.compareTo(b.dueDay);
      });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        // Selector de mes y contador
        Row(
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                if (month == 1) {
                  provider.setYearMonth(year - 1, 12);
                } else {
                  provider.setSelectedMonth(month - 1);
                }
              },
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              KoraDateUtils.monthYearFull(year, month),
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                if (month == 12) {
                  provider.setYearMonth(year + 1, 1);
                } else {
                  provider.setSelectedMonth(month + 1);
                }
              },
              icon: const Icon(Icons.chevron_right_rounded),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$paidCount de ${fixed.length} pagados',
                style: KoraTheme.tabular(tt.labelMedium)
                    .copyWith(color: cs.onPrimaryContainer),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (sorted.isEmpty)
          EmptyStateView(
            icon: Icons.receipt_long_rounded,
            title: 'Sin pagos fijos aún',
            subtitle:
                'Agrega arriendo, luz, agua o internet para llevar tu checklist mensual.',
            actionLabel: '+ Agregar pago fijo',
            onAction: () => _showFixedPaymentDialog(context, provider),
          )
        else ...[
          Card(
            child: Column(
              children: [
                for (var i = 0; i < sorted.length; i++) ...[
                  if (i > 0) const Divider(),
                  Builder(
                    builder: (context) {
                      final fp = sorted[i];
                      final st = provider.statusForFixedPayment(fp.id);
                      final isPaid = st?.paid == true;
                      final cat = provider.categoryById(fp.categoryId);
                      final catColor = Color(cat?.colorHex ?? 0xFF0284C7);

                      return Opacity(
                        opacity: isPaid ? 0.72 : 1.0,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isPaid
                                  ? kora.healthyContainer
                                  : catColor.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isPaid
                                  ? Icons.check_rounded
                                  : AppConstants.iconForName(
                                      cat?.iconName ?? 'bolt',
                                    ),
                              color: isPaid ? kora.healthy : catColor,
                            ),
                          ),
                          title: Text(
                            fp.name,
                            style: tt.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: isPaid
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text(
                            isPaid
                                ? 'Pagado · ${CurrencyFormatter.format(st!.actualAmount)}'
                                : 'Vence día ${fp.dueDay} · Est. ${CurrencyFormatter.format(fp.estimatedAmount)}',
                            style: KoraTheme.tabular(tt.bodySmall),
                          ),
                          trailing: isPaid
                              ? TextButton(
                                  onPressed: () =>
                                      provider.unmarkFixedPaymentPaid(st!),
                                  child: const Text('Deshacer'),
                                )
                              : FilledButton.tonal(
                                  onPressed: () => _payDialog(
                                    context,
                                    provider,
                                    fp,
                                    year,
                                    month,
                                  ),
                                  child: const Text('Pagar'),
                                ),
                          onLongPress: () => _showFixedPaymentDialog(
                            context,
                            provider,
                            existing: fp,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => _showFixedPaymentDialog(context, provider),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Nuevo pago fijo'),
          ),
        ],
      ],
    );
  }

  Future<void> _payDialog(
    BuildContext context,
    KoraProvider provider,
    FixedPayment fp,
    int year,
    int month,
  ) async {
    final ctrl = TextEditingController(text: fp.estimatedAmount.toString());
    final amount = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Pagar ${fp.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            labelText: 'Monto real pagado (COP)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(CurrencyFormatter.parseDigits(ctrl.text)),
            child: const Text('Marcar pagado'),
          ),
        ],
      ),
    );
    if (amount != null && amount > 0) {
      HapticFeedback.lightImpact();
      await provider.markFixedPaymentPaid(
        payment: fp,
        year: year,
        month: month,
        actualAmount: amount,
      );
    }
  }

  Future<void> _showFixedPaymentDialog(
    BuildContext context,
    KoraProvider provider, {
    FixedPayment? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? existing.estimatedAmount.toString() : '',
    );
    final dayCtrl = TextEditingController(
      text: (existing?.dueDay ?? 15).toString(),
    );
    var categoryId = existing?.categoryId ?? 'servicios';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Nuevo pago fijo' : 'Editar pago fijo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre (ej: Internet, Luz)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixText: '\$ ',
                    labelText: 'Monto estimado (COP)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dayCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Día de vencimiento (1 - 31)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: provider.categories.any((c) => c.id == categoryId)
                      ? categoryId
                      : (provider.categories.isNotEmpty
                          ? provider.categories.first.id
                          : null),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: provider.categories
                      .map(
                        (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => categoryId = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(ctx).colorScheme.error,
                ),
                onPressed: () async {
                  await provider.deleteFixedPayment(existing.id);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Eliminar'),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final amount = CurrencyFormatter.parseDigits(amountCtrl.text);
                final day = (int.tryParse(dayCtrl.text.trim()) ?? 1).clamp(1, 31);
                if (name.isEmpty || amount <= 0) return;
                await provider.saveFixedPayment(
                  FixedPayment(
                    id: existing?.id ?? 'fp_${const Uuid().v4().substring(0, 8)}',
                    name: name,
                    estimatedAmount: amount,
                    dueDay: day,
                    categoryId: categoryId,
                    createdAt:
                        existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- SUB-PESTAÑA 2: PRESUPUESTO POR CATEGORÍA ---

class _BudgetTab extends StatelessWidget {
  const _BudgetTab({
    required this.plan,
    required this.year,
    required this.month,
  });

  final AnnualPlan plan;
  final int year;
  final int month;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final provider = context.watch<KoraProvider>();
    final summary = provider.monthlySummary(year, month);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      itemCount: provider.categories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final cat = provider.categories[idx];
        final budget = plan.categoryBudgets[cat.id] ?? 0;
        final spent = summary.spentByCategory[cat.id] ?? 0;
        final ratio = budget <= 0 ? (spent > 0 ? 1.1 : 0.0) : spent / budget;
        final catColor = Color(cat.colorHex);

        return Card(
          child: InkWell(
            onTap: () => _editCategoryBudget(context, provider, plan, cat, budget),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: catColor.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          AppConstants.iconForName(cat.iconName),
                          color: catColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat.name,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Gastado ${CurrencyFormatter.format(spent)} / Tope ${CurrencyFormatter.format(budget)}',
                              style: KoraTheme.tabular(tt.bodySmall),
                            ),
                          ],
                        ),
                      ),
                      TrafficLightBadge(ratio: ratio),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TrafficLightBar(ratio: ratio, height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editCategoryBudget(
    BuildContext context,
    KoraProvider provider,
    AnnualPlan plan,
    Category cat,
    int currentBudget,
  ) async {
    final ctrl = TextEditingController(text: currentBudget.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tope mensual: ${cat.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            labelText: 'Presupuesto mensual (COP)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(CurrencyFormatter.parseDigits(ctrl.text)),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (value != null) {
      final updated = Map<String, int>.from(plan.categoryBudgets);
      updated[cat.id] = value;
      await provider.saveAnnualPlan(plan.copyWith(categoryBudgets: updated));
    }
  }
}

// --- SUB-PESTAÑA 3: COMPRAS DE 1 SOLA VEZ ---

class _OneTimePurchasesTab extends StatelessWidget {
  const _OneTimePurchasesTab({required this.year});

  final int year;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();
    final items = provider.oneTimePurchases;

    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.shopping_bag_outlined,
        title: 'Sin compras puntuales en $year',
        subtitle:
            'Planifica gastos únicos como SOAT, impuestos, llantas o regalos especiales.',
        actionLabel: '+ Planificar compra',
        onAction: () => _showAddPurchaseDialog(context, provider, year),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        Card(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(),
                Builder(
                  builder: (context) {
                    final p = items[i];
                    final cat = provider.categoryById(p.categoryId);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: p.isExecuted
                              ? kora.healthyContainer
                              : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          KoraDateUtils.monthShort(p.month),
                          style: tt.labelMedium?.copyWith(
                            color: p.isExecuted
                                ? kora.healthy
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      title: Text(
                        p.name,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: p.isExecuted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        p.isExecuted
                            ? 'Comprado · ${CurrencyFormatter.format(p.actualAmount ?? p.estimatedAmount)}'
                            : '${cat?.name ?? 'Otros'} · Est. ${CurrencyFormatter.format(p.estimatedAmount)}',
                        style: KoraTheme.tabular(tt.bodySmall),
                      ),
                      trailing: p.isExecuted
                          ? Icon(Icons.check_circle_rounded, color: kora.healthy)
                          : FilledButton.tonal(
                              onPressed: () =>
                                  _executeDialog(context, provider, p),
                              child: const Text('Comprar'),
                            ),
                      onLongPress: () =>
                          _showAddPurchaseDialog(context, provider, year, existing: p),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => _showAddPurchaseDialog(context, provider, year),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva compra puntual'),
        ),
      ],
    );
  }

  Future<void> _executeDialog(
    BuildContext context,
    KoraProvider provider,
    OneTimePurchase purchase,
  ) async {
    final ctrl = TextEditingController(text: purchase.estimatedAmount.toString());
    final amount = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Marcar comprado: ${purchase.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            labelText: 'Valor real pagado (COP)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(CurrencyFormatter.parseDigits(ctrl.text)),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (amount != null && amount > 0) {
      HapticFeedback.lightImpact();
      await provider.executeOneTimePurchase(
        purchase: purchase,
        actualAmount: amount,
      );
    }
  }

  Future<void> _showAddPurchaseDialog(
    BuildContext context,
    KoraProvider provider,
    int year, {
    OneTimePurchase? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? existing.estimatedAmount.toString() : '',
    );
    var month = existing?.month ?? DateTime.now().month;
    var categoryId = existing?.categoryId ?? 'otros';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            existing == null ? 'Nueva compra puntual' : 'Editar compra',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre (ej: SOAT, Impuesto)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixText: '\$ ',
                    labelText: 'Monto estimado (COP)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: month,
                  decoration: const InputDecoration(labelText: 'Mes objetivo'),
                  items: List.generate(
                    12,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(KoraDateUtils.monthFull(i + 1)),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) setState(() => month = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: provider.categories.any((c) => c.id == categoryId)
                      ? categoryId
                      : (provider.categories.isNotEmpty
                          ? provider.categories.first.id
                          : null),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: provider.categories
                      .map(
                        (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => categoryId = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(ctx).colorScheme.error,
                ),
                onPressed: () async {
                  await provider.deleteOneTimePurchase(existing.id);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Eliminar'),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final amount = CurrencyFormatter.parseDigits(amountCtrl.text);
                if (name.isEmpty || amount <= 0) return;
                await provider.saveOneTimePurchase(
                  OneTimePurchase(
                    id: existing?.id ?? 'otp_${const Uuid().v4().substring(0, 8)}',
                    year: year,
                    month: month,
                    name: name,
                    estimatedAmount: amount,
                    categoryId: categoryId,
                    status: existing?.status ?? PurchaseStatus.pending,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
