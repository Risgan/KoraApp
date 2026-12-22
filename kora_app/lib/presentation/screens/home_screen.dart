import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_colors.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/models.dart';
import '../providers/kora_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/member_avatar.dart';
import '../widgets/traffic_light_bar.dart';
import '../widgets/transaction_row.dart';
import 'settings_screen.dart';
import 'transaction_detail_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();

    final now = DateTime.now();
    final member = provider.activeMember ?? MemberProfile.johnRueda;
    final summary = provider.currentMonthSummary;

    // Próximos pagos fijos pendientes del mes actual
    final pendingFixed = provider.fixedPayments.where((fp) {
      final st = provider.statusForFixedPayment(fp.id);
      return st == null || !st.paid;
    }).toList()
      ..sort((a, b) => a.dueDay.compareTo(b.dueDay));

    final topGoals = provider.savingsGoals.take(3).toList();
    final recentTx = provider.transactions.take(5).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Header: Saludo + Mes + Avatar / Ajustes
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${KoraDateUtils.greetingForHour(now.hour)}, ${member.firstName}',
                        style: tt.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            KoraDateUtils.monthYearFull(now.year, now.month),
                            style: tt.bodySmall,
                          ),
                          if (!provider.isCloudSynced) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: kora.infoContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Local',
                                style: tt.labelSmall?.copyWith(
                                  color: kora.info,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MemberAvatar(memberId: member.id, size: 32),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.settings_rounded,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Hero Card: Disponible del mes + Barra + Disponible hoy
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Disponible del mes',
                          style: tt.titleSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        TrafficLightBadge(ratio: summary.executionRatio),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.format(summary.remainingMonthBudget),
                      style: KoraTheme.tabular(tt.displayMedium).copyWith(
                        color: summary.remainingMonthBudget < 0
                            ? kora.exceeded
                            : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TrafficLightBar(ratio: summary.executionRatio, height: 10),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Gastado ${CurrencyFormatter.format(summary.totalExpenses)}',
                          style: KoraTheme.tabular(tt.bodySmall),
                        ),
                        Text(
                          'Tope ${CurrencyFormatter.format(summary.totalBudget)}',
                          style: KoraTheme.tabular(tt.bodySmall),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: cs.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Disponible para hoy:',
                              style: tt.titleSmall?.copyWith(
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(
                              (summary.suggestedDailyBudget -
                                      summary.spentToday)
                                  .clamp(0, 999999999),
                            ),
                            style: KoraTheme.tabular(tt.titleMedium).copyWith(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Próximos pagos fijos
            _SectionHeader(
              title: 'Próximos pagos fijos',
              actionLabel: 'Ver plan',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 10),
            if (pendingFixed.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: kora.healthy),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '¡Todos los pagos fijos de ${KoraDateUtils.monthFull(now.month)} están al día!',
                          style: tt.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 158,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: pendingFixed.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, idx) {
                    final fp = pendingFixed[idx];
                    final cat = provider.categoryById(fp.categoryId);
                    final dueLabel =
                        KoraDateUtils.dueDayLabel(fp.dueDay, now.year, now.month);
                    final daysDiff = fp.dueDay - now.day;
                    final isUrgent = daysDiff <= 2 && daysDiff >= 0;
                    final isOverdue = daysDiff < 0;

                    return SizedBox(
                      width: 168,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    AppConstants.iconForName(
                                      cat?.iconName ?? 'bolt',
                                    ),
                                    size: 18,
                                    color: Color(cat?.colorHex ?? 0xFF0284C7),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      fp.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isOverdue
                                      ? kora.exceededContainer
                                      : isUrgent
                                          ? kora.warningContainer
                                          : cs.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  dueLabel,
                                  style: tt.labelSmall?.copyWith(
                                    color: isOverdue
                                        ? kora.exceeded
                                        : isUrgent
                                            ? kora.warning
                                            : cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                CurrencyFormatter.format(fp.estimatedAmount),
                                style: KoraTheme.tabular(tt.titleMedium),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                height: 34,
                                child: FilledButton.tonal(
                                  style: FilledButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: () =>
                                      _confirmPayFixed(context, provider, fp),
                                  child: const Text('Pagar'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 22),

            // Metas destacadas
            _SectionHeader(
              title: 'Metas del hogar',
              actionLabel: 'Ver todas',
              onAction: () => onNavigateTab(3),
            ),
            const SizedBox(height: 10),
            if (topGoals.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Crea tu primera meta de ahorro para viajes, vacaciones o fondo de emergencia.',
                    style: tt.bodyMedium,
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < topGoals.length; i++) ...[
                      if (i > 0) const Divider(),
                      InkWell(
                        onTap: () => onNavigateTab(3),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    AppConstants.iconForName(
                                      topGoals[i].iconName,
                                    ),
                                    size: 18,
                                    color: Color(topGoals[i].colorHex),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      topGoals[i].name,
                                      style: tt.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${(topGoals[i].progress * 100).round()}%',
                                    style: KoraTheme.tabular(tt.labelMedium)
                                        .copyWith(
                                      color: Color(topGoals[i].colorHex),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TrafficLightBar(
                                ratio: topGoals[i].progress,
                                height: 7,
                                customColor: Color(topGoals[i].colorHex),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${CurrencyFormatter.format(topGoals[i].currentAmount)} de ${CurrencyFormatter.format(topGoals[i].targetAmount)}',
                                style: KoraTheme.tabular(tt.bodySmall),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 22),

            // Movimientos recientes
            _SectionHeader(
              title: 'Movimientos recientes',
              actionLabel: 'Métricas',
              onAction: () => onNavigateTab(4),
            ),
            const SizedBox(height: 8),
            if (recentTx.isEmpty)
              EmptyStateView(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Aún no hay movimientos',
                subtitle:
                    'Escribe en el Chat Rápido algo como "almuerzo 20mil" para empezar.',
                actionLabel: 'Ir al Chat Rápido',
                onAction: () => onNavigateTab(2),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < recentTx.length; i++) ...[
                        if (i > 0) const Divider(),
                        TransactionRow(
                          transaction: recentTx[i],
                          category:
                              provider.categoryById(recentTx[i].categoryId),
                          onTap: () => showTransactionDetailSheet(
                            context,
                            existing: recentTx[i],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmPayFixed(
    BuildContext context,
    KoraProvider provider,
    FixedPayment fp,
  ) async {
    final ctrl = TextEditingController(text: fp.estimatedAmount.toString());
    final now = DateTime.now();

    final amount = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Pagar ${fp.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Confirma el monto real pagado en ${KoraDateUtils.monthFull(now.month)}:',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                prefixText: '\$ ',
                labelText: 'Monto real (COP)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(CurrencyFormatter.parseDigits(ctrl.text)),
            child: const Text('Confirmar pago'),
          ),
        ],
      ),
    );

    if (amount != null && amount > 0) {
      HapticFeedback.lightImpact();
      await provider.markFixedPaymentPaid(
        payment: fp,
        year: now.year,
        month: now.month,
        actualAmount: amount,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${fp.name} marcado como pagado (${CurrencyFormatter.format(amount)})',
            ),
          ),
        );
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(title, style: tt.titleMedium),
        const Spacer(),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
