import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/kora_colors.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/services/csv_exporter.dart';
import '../providers/kora_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/traffic_light_bar.dart';
import '../widgets/transaction_row.dart';
import 'transaction_detail_sheet.dart';

class MetricsScreen extends StatefulWidget {
  const MetricsScreen({super.key});

  @override
  State<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends State<MetricsScreen> {
  int _period = 1; // 0: Día, 1: Mes, 2: Año
  DateTime _selectedDay = DateTime.now();
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  int? _touchedPieIndex;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final provider = context.watch<KoraProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header + Exportar CSV
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Text('Métricas', style: tt.headlineMedium),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => _exportCsv(context, provider),
                    icon: const Icon(Icons.file_download_rounded, size: 18),
                    label: const Text('CSV'),
                  ),
                ],
              ),
            ),

            // Selector Día | Mes | Año
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Día')),
                    ButtonSegment(value: 1, label: Text('Mes')),
                    ButtonSegment(value: 2, label: Text('Año')),
                  ],
                  selected: {_period},
                  onSelectionChanged: (s) => setState(() {
                    _period = s.first;
                    _touchedPieIndex = null;
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: switch (_period) {
                0 => _buildDayView(context, provider),
                1 => _buildMonthView(context, provider),
                _ => _buildYearView(context, provider),
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- VISTA DÍA ---

  Widget _buildDayView(BuildContext context, KoraProvider provider) {
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;

    final dayTx = provider.transactions
        .where(
          (t) =>
              t.year == _selectedDay.year &&
              t.month == _selectedDay.month &&
              t.day == _selectedDay.day,
        )
        .toList();

    final spentDay = dayTx
        .where((t) => t.isOutflow)
        .fold<int>(0, (sum, t) => sum + t.amount);

    final monthSummary =
        provider.monthlySummary(_selectedDay.year, _selectedDay.month);
    final suggested = monthSummary.suggestedDailyBudget;
    final dayRatio = suggested <= 0 ? 0.0 : spentDay / suggested;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        // Selector de fecha
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => setState(
                () => _selectedDay = _selectedDay.subtract(const Duration(days: 1)),
              ),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              KoraDateUtils.fullDayLabel(_selectedDay),
              style: tt.titleMedium,
            ),
            IconButton(
              onPressed: () => setState(
                () => _selectedDay = _selectedDay.add(const Duration(days: 1)),
              ),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 2 KPIs compactos
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gastado este día', style: tt.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(spentDay),
                        style: KoraTheme.tabular(tt.headlineSmall).copyWith(
                          color: kora.trafficLightColor(dayRatio),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sugerido diario', style: tt.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(suggested),
                        style: KoraTheme.tabular(tt.headlineSmall)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Card(
          child: ListTile(
            leading: const Icon(Icons.insights_rounded),
            title: const Text('Promedio diario del mes'),
            trailing: Text(
              '${CurrencyFormatter.format(monthSummary.dailyAverage)}/día',
              style: KoraTheme.tabular(tt.titleSmall)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 18),

        Text('Movimientos del día', style: tt.titleMedium),
        const SizedBox(height: 8),
        if (dayTx.isEmpty)
          const EmptyStateView(
            icon: Icons.event_available_rounded,
            title: 'Sin gastos este día',
            subtitle: 'No se registraron movimientos en esta fecha.',
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < dayTx.length; i++) ...[
                    if (i > 0) const Divider(),
                    TransactionRow(
                      transaction: dayTx[i],
                      category: provider.categoryById(dayTx[i].categoryId),
                      onTap: () => showTransactionDetailSheet(
                        context,
                        existing: dayTx[i],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  // --- VISTA MES ---

  Widget _buildMonthView(BuildContext context, KoraProvider provider) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;

    final summary = provider.monthlySummary(_selectedYear, _selectedMonth);
    final plan = provider.planForYear(_selectedYear);

    // Datos de dona por categoría
    final catEntries = summary.spentByCategory.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final daysCount = KoraDateUtils.daysInMonth(_selectedYear, _selectedMonth);
    var maxDayVal = 0;
    var peakDay = 0;
    for (final e in summary.spentByDay.entries) {
      if (e.value > maxDayVal) {
        maxDayVal = e.value;
        peakDay = e.key;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        // Selector de mes
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => setState(() {
                if (_selectedMonth == 1) {
                  _selectedYear--;
                  _selectedMonth = 12;
                } else {
                  _selectedMonth--;
                }
                _touchedPieIndex = null;
              }),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              KoraDateUtils.monthYearFull(_selectedYear, _selectedMonth),
              style: tt.titleMedium,
            ),
            IconButton(
              onPressed: () => setState(() {
                if (_selectedMonth == 12) {
                  _selectedYear++;
                  _selectedMonth = 1;
                } else {
                  _selectedMonth++;
                }
                _touchedPieIndex = null;
              }),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Balance mensual
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    _BalanceCol(
                      label: 'Ingresos',
                      value: summary.effectiveIncome,
                      color: kora.healthy,
                    ),
                    _BalanceCol(
                      label: 'Gastos',
                      value: summary.totalExpenses,
                      color: cs.secondary,
                    ),
                    _BalanceCol(
                      label: 'Ahorro',
                      value: summary.totalSavings,
                      color: cs.tertiary,
                    ),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Balance neto del mes', style: tt.titleSmall),
                    Text(
                      CurrencyFormatter.format(summary.netBalance,
                          showPlus: true),
                      style: KoraTheme.tabular(tt.titleMedium).copyWith(
                        color: summary.netBalance >= 0
                            ? kora.healthy
                            : kora.exceeded,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Gráfico de Dona por Categoría
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gasto por categoría', style: tt.titleMedium),
                const SizedBox(height: 12),
                if (catEntries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text('Sin gastos registrados en este mes.'),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 210,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 62,
                            pieTouchData: PieTouchData(
                              touchCallback: (event, response) {
                                if (!event.isInterestedForInteractions ||
                                    response?.touchedSection == null) {
                                  return;
                                }
                                setState(() {
                                  _touchedPieIndex = response!
                                      .touchedSection!.touchedSectionIndex;
                                });
                              },
                            ),
                            sections: List.generate(catEntries.length, (i) {
                              final entry = catEntries[i];
                              final cat = provider.categoryById(entry.key);
                              final isTouched = _touchedPieIndex == i;
                              return PieChartSectionData(
                                color: Color(cat?.colorHex ?? 0xFF64748B),
                                value: entry.value.toDouble(),
                                radius: isTouched ? 34 : 28,
                                showTitle: false,
                              );
                            }),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _touchedPieIndex != null &&
                                      _touchedPieIndex! < catEntries.length
                                  ? (provider
                                          .categoryById(
                                            catEntries[_touchedPieIndex!].key,
                                          )
                                          ?.name ??
                                      'Categoría')
                                  : 'Total mes',
                              style: tt.bodySmall,
                            ),
                            Text(
                              CurrencyFormatter.formatCompact(
                                _touchedPieIndex != null &&
                                        _touchedPieIndex! < catEntries.length
                                    ? catEntries[_touchedPieIndex!].value
                                    : summary.totalExpenses,
                              ),
                              style: KoraTheme.tabular(tt.titleLarge)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final entry in catEntries) ...[
                    Builder(
                      builder: (context) {
                        final cat = provider.categoryById(entry.key);
                        final budget = plan?.categoryBudgets[entry.key] ?? 0;
                        final ratio = budget <= 0 ? 1.0 : entry.value / budget;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Color(cat?.colorHex ?? 0xFF64748B),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      cat?.name ?? entry.key,
                                      style: tt.titleSmall,
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.format(entry.value),
                                    style: KoraTheme.tabular(tt.titleSmall)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  if (budget > 0) ...[
                                    const SizedBox(width: 8),
                                    TrafficLightBadge(ratio: ratio),
                                  ],
                                ],
                              ),
                              if (budget > 0) ...[
                                const SizedBox(height: 5),
                                TrafficLightBar(ratio: ratio, height: 6),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Gráfico de Barras Diarias (1..31)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gasto por día del mes', style: tt.titleMedium),
                const SizedBox(height: 4),
                Text(
                  peakDay > 0
                      ? 'Día de mayor gasto: día $peakDay (${CurrencyFormatter.format(maxDayVal)})'
                      : 'Sin gastos diarios aún',
                  style: KoraTheme.tabular(tt.bodySmall),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxDayVal <= 0 ? 100000 : maxDayVal * 1.18,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              final day = val.toInt();
                              if (day == 1 ||
                                  day == 10 ||
                                  day == 20 ||
                                  day == daysCount) {
                                return Text('$day', style: tt.labelSmall);
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(daysCount, (idx) {
                        final day = idx + 1;
                        final val = (summary.spentByDay[day] ?? 0).toDouble();
                        return BarChartGroupData(
                          x: day,
                          barRods: [
                            BarChartRodData(
                              toY: val,
                              width: 5,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(3),
                              ),
                              color: day == peakDay
                                  ? cs.secondary
                                  : cs.primary.withOpacity(0.75),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- VISTA AÑO ---

  Widget _buildYearView(BuildContext context, KoraProvider provider) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;

    final annual = provider.annualSummary(_selectedYear);
    var maxVal = 0;
    for (final m in annual.months) {
      if (m.income > maxVal) maxVal = m.income;
      if (m.expenses > maxVal) maxVal = m.expenses;
      if (m.savings > maxVal) maxVal = m.savings;
    }

    final totalSavedGoals =
        provider.savingsGoals.fold<int>(0, (s, g) => s + g.currentAmount);
    final totalTargetGoals =
        provider.savingsGoals.fold<int>(0, (s, g) => s + g.targetAmount);
    final goalsRatio = totalTargetGoals <= 0
        ? 0.0
        : (totalSavedGoals / totalTargetGoals).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => setState(() => _selectedYear--),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text('$_selectedYear', style: KoraTheme.tabular(tt.titleMedium)),
            IconButton(
              onPressed: () => setState(() => _selectedYear++),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Gráfico comparativo 12 meses
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Comparativa 12 meses', style: tt.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _LegendDot(color: kora.healthy, label: 'Ingresos'),
                    const SizedBox(width: 14),
                    _LegendDot(color: cs.secondary, label: 'Gastos'),
                    const SizedBox(width: 14),
                    _LegendDot(color: cs.tertiary, label: 'Ahorro'),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      maxY: maxVal <= 0 ? 1000000 : maxVal * 1.15,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              final m = val.toInt();
                              if (m < 1 || m > 12) return const SizedBox();
                              return Text(
                                KoraDateUtils.monthShort(m)[0],
                                style: tt.labelSmall,
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: annual.months.map((pt) {
                        return BarChartGroupData(
                          x: pt.month,
                          barsSpace: 2,
                          barRods: [
                            BarChartRodData(
                              toY: pt.income.toDouble(),
                              width: 4,
                              color: kora.healthy,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            BarChartRodData(
                              toY: pt.expenses.toDouble(),
                              width: 4,
                              color: cs.secondary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            BarChartRodData(
                              toY: pt.savings.toDouble(),
                              width: 4,
                              color: cs.tertiary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Acumulado anual
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Acumulado $_selectedYear', style: tt.titleMedium),
                    const Spacer(),
                    TrafficLightBadge(ratio: annual.executionRatio),
                  ],
                ),
                const SizedBox(height: 10),
                TrafficLightBar(ratio: annual.executionRatio, height: 10),
                const SizedBox(height: 8),
                Text(
                  'Ejecutado ${CurrencyFormatter.format(annual.totalExecutedExpenses)} de ${CurrencyFormatter.format(annual.totalPlannedBudget)} planificados',
                  style: KoraTheme.tabular(tt.bodySmall),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Avance global de metas
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Avance global de metas', style: tt.titleMedium),
                    const Spacer(),
                    Text(
                      '${(goalsRatio * 100).round()}%',
                      style: KoraTheme.tabular(tt.titleSmall)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TrafficLightBar(
                  ratio: goalsRatio,
                  height: 10,
                  customColor: cs.tertiary,
                ),
                const SizedBox(height: 8),
                Text(
                  '${CurrencyFormatter.format(totalSavedGoals)} ahorrados de ${CurrencyFormatter.format(totalTargetGoals)}',
                  style: KoraTheme.tabular(tt.bodySmall),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportCsv(BuildContext context, KoraProvider provider) async {
    final txs = _period == 1
        ? provider.transactions
            .where(
              (t) => t.year == _selectedYear && t.month == _selectedMonth,
            )
            .toList()
        : provider.transactions
            .where((t) => t.year == _selectedYear)
            .toList();

    final fileName = _period == 1
        ? 'kora_${_selectedYear}_${_selectedMonth.toString().padLeft(2, '0')}.csv'
        : 'kora_anual_$_selectedYear.csv';

    try {
      await CsvExporter.exportAndShare(
        transactions: txs,
        categories: provider.categories,
        fileName: fileName,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo exportar: $e')),
        );
      }
    }
  }
}

class _BalanceCol extends StatelessWidget {
  const _BalanceCol({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: tt.bodySmall),
          const SizedBox(height: 2),
          Text(
            CurrencyFormatter.formatCompact(value),
            style: KoraTheme.tabular(tt.titleMedium).copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
