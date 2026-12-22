import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/models.dart';
import '../providers/kora_provider.dart';
import '../widgets/member_avatar.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context, {
  Transaction? existing,
  String? initialDescription,
  int? initialAmount,
  String? initialCategoryId,
  String? initialType,
  DateTime? initialDate,
  String? originalChatText,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _TransactionDetailSheet(
      existing: existing,
      initialDescription: initialDescription,
      initialAmount: initialAmount,
      initialCategoryId: initialCategoryId,
      initialType: initialType,
      initialDate: initialDate,
      originalChatText: originalChatText,
    ),
  );
}

class _TransactionDetailSheet extends StatefulWidget {
  const _TransactionDetailSheet({
    this.existing,
    this.initialDescription,
    this.initialAmount,
    this.initialCategoryId,
    this.initialType,
    this.initialDate,
    this.originalChatText,
  });

  final Transaction? existing;
  final String? initialDescription;
  final int? initialAmount;
  final String? initialCategoryId;
  final String? initialType;
  final DateTime? initialDate;
  final String? originalChatText;

  @override
  State<_TransactionDetailSheet> createState() =>
      _TransactionDetailSheetState();
}

class _TransactionDetailSheetState extends State<_TransactionDetailSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _descCtrl;
  late String _type;
  late String _categoryId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final tx = widget.existing;
    final amount = tx?.amount ?? widget.initialAmount ?? 0;
    _amountCtrl = TextEditingController(
      text: amount > 0 ? amount.toString() : '',
    );
    _descCtrl = TextEditingController(
      text: tx?.description ?? widget.initialDescription ?? '',
    );
    _type = tx?.type ?? widget.initialType ?? TransactionType.expense;
    _categoryId = tx?.categoryId ?? widget.initialCategoryId ?? 'alimentacion';
    _date = tx != null
        ? DateTime.fromMillisecondsSinceEpoch(tx.dateEpochMillis)
        : (widget.initialDate ?? DateTime.now());
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = CurrencyFormatter.parseDigits(_amountCtrl.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto mayor a \$0')),
      );
      return;
    }

    final provider = context.read<KoraProvider>();
    final existing = widget.existing;
    final desc = _descCtrl.text.trim().isEmpty
        ? (provider.categoryById(_categoryId)?.name ?? 'Movimiento')
        : _descCtrl.text.trim();

    final tx = Transaction(
      id: existing?.id ?? const Uuid().v4(),
      type: _type,
      amount: amount,
      categoryId: _categoryId,
      description: desc,
      dateEpochMillis: _date.millisecondsSinceEpoch,
      year: _date.year,
      month: _date.month,
      day: _date.day,
      recordedBy: existing?.recordedBy ??
          (provider.activeMember ?? MemberProfile.johnRueda).id,
      originalChatText: existing?.originalChatText ?? widget.originalChatText,
      referenceId: existing?.referenceId,
      createdAt: existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );

    HapticFeedback.lightImpact();
    await provider.saveTransaction(tx);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar movimiento?'),
        content: Text(
          'Se eliminará "${existing.description}" por ${CurrencyFormatter.format(existing.amount)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<KoraProvider>().deleteTransaction(existing.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('es', 'CO'),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final provider = context.watch<KoraProvider>();
    final categories = provider.categories;
    final existing = widget.existing;
    final recordedBy = existing?.recordedBy ??
        (provider.activeMember ?? MemberProfile.johnRueda).id;
    final member = MemberProfile.fromId(recordedBy) ?? MemberProfile.johnRueda;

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
            Row(
              children: [
                Text(
                  existing == null ? 'Nuevo movimiento' : 'Editar movimiento',
                  style: tt.titleMedium,
                ),
                const Spacer(),
                MemberAvatar(memberId: member.id, size: 22),
                const SizedBox(width: 6),
                Text(member.firstName, style: tt.bodySmall),
              ],
            ),
            if ((existing?.originalChatText ?? widget.originalChatText) !=
                null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Chat: "${existing?.originalChatText ?? widget.originalChatText}"',
                    style: tt.bodySmall,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Gasto'),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Ingreso'),
                ),
                ButtonSegment(
                  value: TransactionType.savings,
                  label: Text('Ahorro'),
                ),
              ],
              selected: {
                _type == TransactionType.income ||
                        _type == TransactionType.savings
                    ? _type
                    : TransactionType.expense,
              },
              onSelectionChanged: (set) {
                setState(() => _type = set.first);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: KoraTheme.tabular(tt.displayMedium),
              decoration: InputDecoration(
                prefixText: '\$ ',
                prefixStyle: KoraTheme.tabular(tt.headlineMedium)
                    .copyWith(color: cs.onSurfaceVariant),
                hintText: '0',
                labelText: 'Monto (COP)',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción o nota',
                hintText: 'Ej: Almuerzo, Mercado D1...',
              ),
            ),
            const SizedBox(height: 14),
            Text('Categoría', style: tt.labelMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final cat = categories[idx];
                  final selected = cat.id == _categoryId;
                  final catColor = Color(cat.colorHex);
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => setState(() => _categoryId = cat.id),
                    avatar: Icon(
                      AppConstants.iconForName(cat.iconName),
                      size: 16,
                      color: selected ? cs.onPrimaryContainer : catColor,
                    ),
                    label: Text(cat.name),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Text('Fecha', style: tt.labelMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                ActionChip(
                  label: const Text('Hoy'),
                  onPressed: () => setState(() => _date = DateTime.now()),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('Ayer'),
                  onPressed: () => setState(
                    () => _date = DateTime.now().subtract(
                      const Duration(days: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text(
                      KoraDateUtils.fullDayLabel(_date),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _save,
              child: Text(
                existing == null ? 'Guardar movimiento' : 'Guardar cambios',
              ),
            ),
            if (existing != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: cs.error),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Eliminar movimiento'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
