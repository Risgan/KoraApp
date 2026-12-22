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
import '../../domain/services/budget_calculator.dart';
import '../../domain/services/colombian_holidays.dart';
import '../providers/kora_provider.dart';
import 'traffic_light_bar.dart';

class AnnualCalendarTab extends StatefulWidget {
  const AnnualCalendarTab({
    super.key,
    required this.year,
    required this.month,
    required this.onMonthChanged,
  });

  final int year;
  final int month;
  final ValueChanged<int> onMonthChanged;

  @override
  State<AnnualCalendarTab> createState() => _AnnualCalendarTabState();
}

class _AnnualCalendarTabState extends State<AnnualCalendarTab> {
  late DateTime _selectedDate;
  bool _showAllYearPlans = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = _clampDate(widget.year, widget.month, DateTime.now().day);
  }

  @override
  void didUpdateWidget(covariant AnnualCalendarTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year || oldWidget.month != widget.month) {
      _selectedDate = _clampDate(widget.year, widget.month, _selectedDate.day);
    }
  }

  DateTime _clampDate(int year, int month, int day) {
    final maxDay = KoraDateUtils.daysInMonth(year, month);
    return DateTime(year, month, day.clamp(1, maxDay));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();

    final year = widget.year;
    final month = widget.month;

    final holidaysMap = ColombianHolidays.mapForYear(year);
    final monthHolidays = ColombianHolidays.forMonth(year, month);

    // Metas con fecha objetivo en el año seleccionado
    final yearGoals = provider.savingsGoals.where((g) {
      if (g.targetDateEpochMillis == null) return false;
      final dt = DateTime.fromMillisecondsSinceEpoch(g.targetDateEpochMillis!);
      return dt.year == year;
    }).toList()
      ..sort(
        (a, b) => a.targetDateEpochMillis!.compareTo(b.targetDateEpochMillis!),
      );

    final yearOneTime = provider.oneTimePurchases;

    // Meses que tienen al menos un plan agendado (meta o compra puntual)
    final monthsWithPlans = <int>{};
    for (final g in yearGoals) {
      final dt = DateTime.fromMillisecondsSinceEpoch(g.targetDateEpochMillis!);
      monthsWithPlans.add(dt.month);
    }
    for (final p in yearOneTime) {
      monthsWithPlans.add(p.month);
    }

    // Días del mes seleccionado que tienen metas agendadas
    final goalsByDay = <int, List<SavingsGoal>>{};
    for (final g in yearGoals) {
      final dt = DateTime.fromMillisecondsSinceEpoch(g.targetDateEpochMillis!);
      if (dt.month == month) {
        goalsByDay.putIfAbsent(dt.day, () => []).add(g);
      }
    }

    // Resumen anual: total planes + ahorro mensual sugerido acumulado
    final totalYearPlans = yearGoals.length + yearOneTime.length;
    final totalMonthlySuggested = yearGoals.fold<int>(0, (sum, g) {
      return sum + (BudgetCalculator.suggestedMonthlyQuota(g) ?? 0);
    });

    final selectedKey = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final selectedHoliday = holidaysMap[selectedKey];
    final selectedDayGoals = goalsByDay[_selectedDate.day] ?? const [];

    // Planes a mostrar en la lista inferior
    final visibleGoals = _showAllYearPlans
        ? yearGoals
        : yearGoals.where((g) {
            final dt =
                DateTime.fromMillisecondsSinceEpoch(g.targetDateEpochMillis!);
            return dt.month == month;
          }).toList();

    final visibleOneTime = _showAllYearPlans
        ? yearOneTime
        : yearOneTime.where((p) => p.month == month).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        // 1. Tarjeta resumen anual del calendario
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.primaryContainer.withOpacity(0.85),
                cs.secondaryContainer.withOpacity(0.85),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planes en $year',
                      style: tt.labelMedium?.copyWith(
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalYearPlans agendados',
                      style: KoraTheme.tabular(tt.titleLarge).copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 38,
                color: cs.onPrimaryContainer.withOpacity(0.18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Ahorro sugerido/mes',
                      style: tt.labelMedium?.copyWith(
                        color: cs.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(totalMonthlySuggested),
                      style: KoraTheme.tabular(tt.titleLarge).copyWith(
                        color: cs.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Selector de mes (< Mes Año > + chips 12 meses)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                if (month == 1) {
                  provider.setYearMonth(year - 1, 12);
                } else {
                  widget.onMonthChanged(month - 1);
                }
              },
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              KoraDateUtils.monthYearFull(year, month),
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                if (month == 12) {
                  provider.setYearMonth(year + 1, 1);
                } else {
                  widget.onMonthChanged(month + 1);
                }
              },
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 12,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final m = idx + 1;
              final isSel = m == month;
              final hasPlans = monthsWithPlans.contains(m);
              return ChoiceChip(
                selected: isSel,
                visualDensity: VisualDensity.compact,
                showCheckmark: false,
                onSelected: (_) => widget.onMonthChanged(m),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(KoraDateUtils.monthShort(m)),
                    if (hasPlans) ...[
                      const SizedBox(width: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isSel ? cs.onSecondaryContainer : cs.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // 3. Grilla visual del calendario del mes (Lun - Dom)
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              children: [
                // Encabezado días de la semana
                Row(
                  children: const ['L', 'M', 'M', 'J', 'V', 'S', 'D']
                      .map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                _buildCalendarGrid(
                  context: context,
                  year: year,
                  month: month,
                  holidaysMap: holidaysMap,
                  goalsByDay: goalsByDay,
                ),
                const SizedBox(height: 10),
                // Leyenda compacta
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _CalendarLegendDot(
                      color: kora.healthy,
                      label: 'Festivo Colombia',
                    ),
                    const SizedBox(width: 16),
                    _CalendarLegendDot(
                      color: cs.secondary,
                      label: 'Plan / Meta',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 4. Panel del día seleccionado + botón rápido Agendar
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.event_rounded, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_selectedDate.day} de ${KoraDateUtils.monthFull(_selectedDate.month)} de ${_selectedDate.year}',
                        style: tt.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                if (selectedHoliday != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: kora.healthyContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.celebration_rounded,
                          size: 16,
                          color: kora.healthy,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Festivo en Colombia · ${selectedHoliday.name}',
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (selectedDayGoals.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final g in selectedDayGoals)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            AppConstants.iconForName(g.iconName),
                            size: 16,
                            color: Color(g.colorHex),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              g.name,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(g.targetAmount),
                            style: KoraTheme.tabular(tt.labelMedium)
                                .copyWith(color: cs.secondary),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.secondary,
                    foregroundColor: cs.onSecondary,
                  ),
                  onPressed: () => showSchedulePlanSheet(
                    context,
                    initialDate: _selectedDate,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    'Agendar plan para el ${_selectedDate.day} de ${KoraDateUtils.monthShort(_selectedDate.month)}',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 5. Festivos del mes actual (para identificar puentes largos)
        if (monthHolidays.isNotEmpty) ...[
          Text(
            'Festivos de ${KoraDateUtils.monthFull(month)} ($year)',
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < monthHolidays.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    dense: true,
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: kora.healthyContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${monthHolidays[i].date.day}',
                        style: KoraTheme.tabular(tt.titleSmall).copyWith(
                          color: kora.healthy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(monthHolidays[i].name),
                    subtitle: Text(
                      KoraDateUtils.weekdayNamesShort[
                          (monthHolidays[i].date.weekday - 1).clamp(0, 6)],
                    ),
                    trailing: monthHolidays[i].isBridgeMonday
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Puente',
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : null,
                    onTap: () => setState(
                      () => _selectedDate = monthHolidays[i].date,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 6. Planes agendados (mes vs todo el año)
        Row(
          children: [
            Expanded(
              child: Text(
                _showAllYearPlans
                    ? 'Todos los planes de $year'
                    : 'Planes en ${KoraDateUtils.monthFull(month)}',
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            FilterChip(
              selected: _showAllYearPlans,
              visualDensity: VisualDensity.compact,
              label: Text('Ver todo $year'),
              onSelected: (v) => setState(() => _showAllYearPlans = v),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (visibleGoals.isEmpty && visibleOneTime.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _showAllYearPlans
                    ? 'Aún no hay planes agendados para $year. Toca un día en el calendario para agendar viajes, vacaciones o compras.'
                    : 'No hay planes agendados en ${KoraDateUtils.monthFull(month)}. Toca un día arriba para agendar uno.',
                style: tt.bodySmall,
              ),
            ),
          )
        else ...[
          for (final g in visibleGoals) ...[
            _CalendarGoalCard(
              goal: g,
              onContribute: () => _quickContribute(context, provider, g),
            ),
            const SizedBox(height: 10),
          ],
          for (final p in visibleOneTime) ...[
            Card(
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.shopping_bag_rounded,
                    color: cs.onTertiaryContainer,
                    size: 20,
                  ),
                ),
                title: Text(
                  p.name,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Compra 1 vez · ${KoraDateUtils.monthFull(p.month)} ${p.year}',
                  style: tt.bodySmall,
                ),
                trailing: Text(
                  CurrencyFormatter.format(p.actualAmount ?? p.estimatedAmount),
                  style: KoraTheme.tabular(tt.titleSmall)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Widget _buildCalendarGrid({
    required BuildContext context,
    required int year,
    required int month,
    required Map<DateTime, ColombianHoliday> holidaysMap,
    required Map<int, List<SavingsGoal>> goalsByDay,
  }) {
    final cs = Theme.of(context).colorScheme;
    final kora = context.koraColors;

    final firstDay = DateTime(year, month, 1);
    final leadingEmpty = firstDay.weekday - 1; // Lunes = 1 -> 0
    final totalDays = KoraDateUtils.daysInMonth(year, month);
    final totalCells = ((leadingEmpty + totalDays + 6) ~/ 7) * 7;
    final today = DateTime.now();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 1.0,
      ),
      itemCount: totalCells,
      itemBuilder: (_, idx) {
        final dayNum = idx - leadingEmpty + 1;
        if (dayNum < 1 || dayNum > totalDays) {
          return const SizedBox.shrink();
        }
        final date = DateTime(year, month, dayNum);
        final isSelected = KoraDateUtils.isSameDay(date, _selectedDate);
        final isToday = KoraDateUtils.isSameDay(date, today);
        final isHoliday = holidaysMap.containsKey(date);
        final hasPlan = goalsByDay.containsKey(dayNum);

        Color? bg;
        Color textColor = cs.onSurface;
        if (isSelected) {
          bg = cs.secondary;
          textColor = cs.onSecondary;
        } else if (isHoliday) {
          bg = kora.healthyContainer.withOpacity(0.8);
          textColor = cs.onSurface;
        } else if (isToday) {
          bg = cs.primaryContainer;
          textColor = cs.onPrimaryContainer;
        }

        return InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedDate = date);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: isToday && !isSelected
                  ? Border.all(color: cs.primary, width: 1.5)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: KoraTheme.tabular(
                    TextStyle(
                      fontSize: 13,
                      fontWeight: (isSelected || isToday || isHoliday)
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isHoliday)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.onSecondary : kora.healthy,
                          shape: BoxShape.circle,
                        ),
                      ),
                    if (hasPlan)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isSelected ? cs.onSecondary : cs.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _quickContribute(
    BuildContext context,
    KoraProvider provider,
    SavingsGoal goal,
  ) async {
    final quota = BudgetCalculator.suggestedMonthlyQuota(goal);
    final ctrl = TextEditingController(
      text: quota != null && quota > 0 ? quota.toString() : '',
    );
    final amount = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Aportar a ${goal.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            labelText: 'Monto a aportar (COP)',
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
            child: const Text('Aportar'),
          ),
        ],
      ),
    );
    if (amount != null && amount > 0) {
      HapticFeedback.lightImpact();
      await provider.addGoalContribution(
        goal: goal,
        amount: amount,
        note: 'Desde Plan Anual',
      );
    }
  }
}

class _CalendarGoalCard extends StatelessWidget {
  const _CalendarGoalCard({
    required this.goal,
    required this.onContribute,
  });

  final SavingsGoal goal;
  final VoidCallback onContribute;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final color = Color(goal.colorHex);
    final quota = BudgetCalculator.suggestedMonthlyQuota(goal);
    final targetDate = goal.targetDateEpochMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(goal.targetDateEpochMillis!)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppConstants.iconForName(goal.iconName),
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        style: tt.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (targetDate != null)
                        Text(
                          '${targetDate.day} ${KoraDateUtils.monthShort(targetDate.month)} ${targetDate.year}',
                          style: tt.bodySmall,
                        ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: onContribute,
                  child: const Text('+ Aportar'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TrafficLightBar(
              ratio: goal.progress,
              height: 8,
              customColor: color,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${CurrencyFormatter.format(goal.currentAmount)} / ${CurrencyFormatter.format(goal.targetAmount)}',
                  style: KoraTheme.tabular(tt.bodySmall),
                ),
                if (quota != null && quota > 0)
                  Text(
                    '${CurrencyFormatter.format(quota)}/mes',
                    style: KoraTheme.tabular(tt.labelMedium).copyWith(
                      color: cs.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarLegendDot extends StatelessWidget {
  const _CalendarLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

/// Modal "Agendar Plan en el Calendario" con simulador de ahorro mensual en vivo.
Future<void> showSchedulePlanSheet(
  BuildContext context, {
  required DateTime initialDate,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SchedulePlanSheet(initialDate: initialDate),
  );
}

class _SchedulePlanSheet extends StatefulWidget {
  const _SchedulePlanSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_SchedulePlanSheet> createState() => _SchedulePlanSheetState();
}

class _SchedulePlanSheetState extends State<_SchedulePlanSheet> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  late DateTime _targetDate;
  String _selectedIcon = 'flight';
  String _selectedGoalType = GoalType.travel;
  int _selectedColor = 0xFF2563EB;
  bool _saveAsMonthlyGoal = true;

  static const _quickSuggestions = [
    'Viaje Dubái',
    'Viaje Amazonas',
    'Compra carro',
    'Cena navideña',
    'Vacaciones',
  ];

  static const _typeOptions = [
    (icon: 'flight', label: 'Viaje', type: GoalType.travel, color: 0xFF2563EB),
    (
      icon: 'beach_access',
      label: 'Vacaciones',
      type: GoalType.vacation,
      color: 0xFF0284C7
    ),
    (
      icon: 'directions_car',
      label: 'Compra',
      type: GoalType.purchase,
      color: 0xFF0F766E
    ),
    (
      icon: 'celebration',
      label: 'Celebración',
      type: GoalType.other,
      color: 0xFF6366F1
    ),
    (icon: 'home', label: 'Hogar', type: GoalType.purchase, color: 0xFF14B8A6),
  ];

  @override
  void initState() {
    super.initState();
    _targetDate = widget.initialDate;
    _amountCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  int _monthsUntil(DateTime target) {
    final now = DateTime.now();
    var months = (target.year - now.year) * 12 + (target.month - now.month);
    if (target.day > now.day) {
      months += 1;
    }
    return months < 1 ? 1 : months;
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final amount = CurrencyFormatter.parseDigits(_amountCtrl.text);
    if (name.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa el nombre del plan y un presupuesto mayor a \$0'),
        ),
      );
      return;
    }

    final provider = context.read<KoraProvider>();
    HapticFeedback.mediumImpact();

    if (_saveAsMonthlyGoal) {
      await provider.saveSavingsGoal(
        SavingsGoal(
          id: 'goal_${const Uuid().v4().substring(0, 8)}',
          name: name,
          iconName: _selectedIcon,
          colorHex: _selectedColor,
          targetAmount: amount,
          currentAmount: 0,
          targetDateEpochMillis: _targetDate.millisecondsSinceEpoch,
          type: _selectedGoalType,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } else {
      await provider.saveOneTimePurchase(
        OneTimePurchase(
          id: 'otp_${const Uuid().v4().substring(0, 8)}',
          year: _targetDate.year,
          month: _targetDate.month,
          name: name,
          estimatedAmount: amount,
          categoryId: _selectedGoalType == GoalType.travel ||
                  _selectedGoalType == GoalType.vacation
              ? 'ocio'
              : 'otros',
        ),
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _saveAsMonthlyGoal
                ? 'Plan "$name" agendado como meta de ahorro mensual'
                : 'Plan "$name" agendado como compra puntual',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;

    final amount = CurrencyFormatter.parseDigits(_amountCtrl.text);
    final monthsLeft = _monthsUntil(_targetDate);
    final monthlyQuota = amount > 0 ? (amount / monthsLeft).ceil() : 0;
    final perPerson = amount > 0 ? (monthlyQuota / 2).ceil() : 0;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Agendar Plan en el Calendario', style: tt.titleLarge),
            const SizedBox(height: 12),

            // Sugerencias rápidas
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _quickSuggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final s = _quickSuggestions[idx];
                  return ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(s),
                    onPressed: () {
                      _nameCtrl.text = s;
                      setState(() {});
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre del plan',
                hintText: 'Ej: Viaje Amazonas, Compra carro...',
              ),
            ),
            const SizedBox(height: 12),

            // Fecha objetivo
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _targetDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  locale: const Locale('es', 'CO'),
                );
                if (picked != null) {
                  setState(() => _targetDate = picked);
                }
              },
              icon: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(
                'Fecha objetivo: ${_targetDate.day} de ${KoraDateUtils.monthFull(_targetDate.month)} de ${_targetDate.year}',
              ),
            ),
            const SizedBox(height: 12),

            // Tipo / Ícono
            Text('Tipo de plan', style: tt.labelMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _typeOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final opt = _typeOptions[idx];
                  final sel = _selectedIcon == opt.icon;
                  return ChoiceChip(
                    selected: sel,
                    avatar: Icon(
                      AppConstants.iconForName(opt.icon),
                      size: 16,
                      color: sel ? cs.onPrimaryContainer : Color(opt.color),
                    ),
                    label: Text(opt.label),
                    onSelected: (_) => setState(() {
                      _selectedIcon = opt.icon;
                      _selectedGoalType = opt.type;
                      _selectedColor = opt.color;
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Presupuesto estimado
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: '\$ ',
                labelText: 'Presupuesto estimado (COP)',
                hintText: 'Ej: 6000000',
              ),
            ),

            // Simulador de ahorro mensual en vivo
            if (amount > 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kora.healthyContainer.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cs.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calculate_rounded,
                          size: 18,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Faltan $monthsLeft ${monthsLeft == 1 ? 'mes' : 'meses'} para esta fecha',
                          style: tt.labelMedium?.copyWith(color: cs.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Ahorro sugerido:', style: tt.bodyMedium),
                        Text(
                          '${CurrencyFormatter.format(monthlyQuota)} / mes',
                          style: KoraTheme.tabular(tt.titleMedium).copyWith(
                            color: cs.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Por persona (John y Laura):',
                          style: tt.bodySmall,
                        ),
                        Text(
                          '${CurrencyFormatter.format(perPerson)} / mes c/u',
                          style: KoraTheme.tabular(tt.titleSmall).copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),

            // Switch crear como Meta mensual vs Compra 1 vez
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Activar ahorro mes a mes (crear como Meta)'),
              subtitle: Text(
                _saveAsMonthlyGoal
                    ? 'Se guarda en Metas y puedes aportar desde el Chat Rápido'
                    : 'Se guarda como compra puntual en Compras 1 Vez',
                style: tt.bodySmall,
              ),
              value: _saveAsMonthlyGoal,
              onChanged: (v) => setState(() => _saveAsMonthlyGoal = v),
            ),
            const SizedBox(height: 14),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.secondary,
                foregroundColor: cs.onSecondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _save,
              child: const Text('Guardar plan en el calendario'),
            ),
          ],
        ),
      ),
    );
  }
}
