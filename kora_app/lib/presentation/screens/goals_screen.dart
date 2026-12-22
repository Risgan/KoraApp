import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/models.dart';
import '../../domain/services/budget_calculator.dart';
import '../providers/kora_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/member_avatar.dart';
import '../widgets/traffic_light_bar.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final provider = context.watch<KoraProvider>();
    final goals = provider.savingsGoals;

    final totalSaved =
        goals.fold<int>(0, (sum, g) => sum + g.currentAmount);
    final totalTarget =
        goals.fold<int>(0, (sum, g) => sum + g.targetAmount);
    final globalRatio =
        totalTarget <= 0 ? 0.0 : (totalSaved / totalTarget).clamp(0.0, 1.0);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Row(
              children: [
                Text('Metas y Ahorros', style: tt.headlineMedium),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _showGoalDialog(context, provider),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Nueva'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Banner resumen del hogar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.tertiaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Total ahorrado del hogar',
                        style: tt.titleSmall?.copyWith(
                          color: cs.onTertiaryContainer,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(globalRatio * 100).round()}%',
                        style: KoraTheme.tabular(tt.titleSmall).copyWith(
                          color: cs.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(totalSaved),
                    style: KoraTheme.tabular(tt.displayMedium).copyWith(
                      color: cs.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${goals.length} metas activas · Objetivo total ${CurrencyFormatter.format(totalTarget)}',
                    style: KoraTheme.tabular(tt.bodySmall).copyWith(
                      color: cs.onTertiaryContainer.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (goals.isEmpty)
              EmptyStateView(
                icon: Icons.savings_outlined,
                title: 'Empiecen su primera alcancía',
                subtitle:
                    'Crea metas para vacaciones, viajes, compras grandes o fondo de emergencia.',
                actionLabel: '+ Nueva Meta',
                onAction: () => _showGoalDialog(context, provider),
              )
            else
              for (final goal in goals) ...[
                _GoalCard(
                  goal: goal,
                  onContribute: () =>
                      _showContributeSheet(context, provider, goal),
                  onOpenHistory: () =>
                      _showGoalHistorySheet(context, provider, goal),
                  onEdit: () =>
                      _showGoalDialog(context, provider, existing: goal),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _showContributeSheet(
    BuildContext context,
    KoraProvider provider,
    SavingsGoal goal,
  ) async {
    final quota = BudgetCalculator.suggestedMonthlyQuota(goal);
    final amountCtrl = TextEditingController(
      text: quota != null && quota > 0 ? quota.toString() : '',
    );
    final noteCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Aportar a ${goal.name}',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final preset in [50000, 100000, 200000, if (quota != null && quota > 0) quota])
                  ActionChip(
                    label: Text('+${CurrencyFormatter.formatCompact(preset)}'),
                    onPressed: () => amountCtrl.text = preset.toString(),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                prefixText: '\$ ',
                labelText: 'Monto a aportar (COP)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Ej: Quincena, prima, ahorro extra',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                final amount = CurrencyFormatter.parseDigits(amountCtrl.text);
                if (amount <= 0) return;
                HapticFeedback.mediumImpact();
                await provider.addGoalContribution(
                  goal: goal,
                  amount: amount,
                  note: noteCtrl.text.trim(),
                );
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '¡Aporte de ${CurrencyFormatter.format(amount)} sumado a ${goal.name}!',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Confirmar aporte'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showGoalHistorySheet(
    BuildContext context,
    KoraProvider provider,
    SavingsGoal goal,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Historial · ${goal.name}',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _showGoalDialog(context, provider, existing: goal);
                  },
                  child: const Text('Editar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<GoalContribution>>(
              stream: provider.watchGoalContributions(goal.id),
              builder: (context, snapshot) {
                final list = snapshot.data ?? const [];
                if (list.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('Aún no hay aportes registrados.')),
                  );
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (_, idx) {
                      final c = list[idx];
                      final member = MemberProfile.fromId(c.recordedBy) ??
                          MemberProfile.johnRueda;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: MemberAvatar(memberId: member.id, size: 34),
                        title: Text(
                          c.note.isEmpty ? 'Aporte de ${member.firstName}' : c.note,
                        ),
                        subtitle: Text(
                          KoraDateUtils.relativeDayLabel(c.dateEpochMillis),
                        ),
                        trailing: Text(
                          CurrencyFormatter.format(c.amount, showPlus: true),
                          style: KoraTheme.tabular(
                            Theme.of(ctx).textTheme.titleSmall,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showGoalDialog(
    BuildContext context,
    KoraProvider provider, {
    SavingsGoal? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final targetCtrl = TextEditingController(
      text: existing != null ? existing.targetAmount.toString() : '',
    );
    var selectedIcon = existing?.iconName ?? 'beach_access';
    var selectedColor = existing?.colorHex ?? 0xFF2563EB;
    DateTime? targetDate = existing?.targetDateEpochMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(existing!.targetDateEpochMillis!)
        : DateTime(DateTime.now().year, 12, 15);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Nueva Meta' : 'Editar Meta'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre (ej: Viaje a Santa Marta)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixText: '\$ ',
                    labelText: 'Monto objetivo (COP)',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: targetDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2040),
                      locale: const Locale('es', 'CO'),
                    );
                    if (picked != null) {
                      setState(() => targetDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    targetDate == null
                        ? 'Sin fecha límite'
                        : 'Meta: ${KoraDateUtils.monthYearShort(targetDate!.year, targetDate!.month)}',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    'beach_access',
                    'flight',
                    'shield',
                    'tv',
                    'home',
                    'directions_car',
                    'savings',
                  ].map((icon) {
                    final sel = selectedIcon == icon;
                    return InkWell(
                      onTap: () => setState(() => selectedIcon = icon),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: sel
                              ? Theme.of(ctx).colorScheme.primaryContainer
                              : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(AppConstants.iconForName(icon), size: 20),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: AppConstants.categoryPalette.take(6).map((hex) {
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = hex),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Color(hex),
                          shape: BoxShape.circle,
                          border: selectedColor == hex
                              ? Border.all(
                                  color: Theme.of(ctx).colorScheme.onSurface,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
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
                  await provider.deleteSavingsGoal(existing.id);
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
                final target = CurrencyFormatter.parseDigits(targetCtrl.text);
                if (name.isEmpty || target <= 0) return;
                await provider.saveSavingsGoal(
                  SavingsGoal(
                    id: existing?.id ??
                        'goal_${const Uuid().v4().substring(0, 8)}',
                    name: name,
                    iconName: selectedIcon,
                    colorHex: selectedColor,
                    targetAmount: target,
                    currentAmount: existing?.currentAmount ?? 0,
                    targetDateEpochMillis: targetDate?.millisecondsSinceEpoch,
                    createdAt: existing?.createdAt ??
                        DateTime.now().millisecondsSinceEpoch,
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

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onContribute,
    required this.onOpenHistory,
    required this.onEdit,
  });

  final SavingsGoal goal;
  final VoidCallback onContribute;
  final VoidCallback onOpenHistory;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final goalColor = Color(goal.colorHex);
    final quota = BudgetCalculator.suggestedMonthlyQuota(goal);
    final pct = (goal.progress * 100).round();

    String? targetDateLabel;
    if (goal.targetDateEpochMillis != null) {
      final dt =
          DateTime.fromMillisecondsSinceEpoch(goal.targetDateEpochMillis!);
      targetDateLabel = 'Meta: ${KoraDateUtils.monthYearShort(dt.year, dt.month)}';
    }

    return Card(
      child: InkWell(
        onTap: onOpenHistory,
        onLongPress: onEdit,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: goalColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      AppConstants.iconForName(goal.iconName),
                      color: goalColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(goal.name, style: tt.titleMedium),
                        if (targetDateLabel != null)
                          Text(targetDateLabel, style: tt.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: goalColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$pct%',
                      style: KoraTheme.tabular(tt.labelMedium).copyWith(
                        color: goalColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    CurrencyFormatter.format(goal.currentAmount),
                    style: KoraTheme.tabular(tt.headlineSmall)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'de ${CurrencyFormatter.format(goal.targetAmount)}',
                    style: KoraTheme.tabular(tt.bodySmall),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TrafficLightBar(
                ratio: goal.progress,
                height: 10,
                customColor: goalColor,
              ),
              if (quota != null && quota > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded,
                          size: 16, color: cs.tertiary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ahorra ${CurrencyFormatter.format(quota)}/mes para llegar a tiempo',
                          style: KoraTheme.tabular(tt.bodySmall).copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    onPressed: onOpenHistory,
                    child: const Text('Ver aportes'),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: onContribute,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Aportar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
