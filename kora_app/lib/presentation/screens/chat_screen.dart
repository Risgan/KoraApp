import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_colors.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/models.dart';
import '../../domain/parser/parsed_chat_intent.dart';
import '../providers/kora_provider.dart';
import '../widgets/member_avatar.dart';
import 'transaction_detail_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send([String? presetText]) {
    final text = (presetText ?? _inputCtrl.text).trim();
    if (text.isEmpty) return;
    HapticFeedback.lightImpact();
    context.read<KoraProvider>().sendChatMessage(text);
    _inputCtrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 200,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _prefillChip(String word) {
    final prefix = '${word.toLowerCase()} ';
    _inputCtrl.text = prefix;
    _inputCtrl.selection = TextSelection.fromPosition(
      TextPosition(offset: prefix.length),
    );
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();
    final entries = provider.chatEntries;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Chat Rápido', style: tt.headlineMedium),
                        Text(
                          'Escribe en español · Motor local instantáneo',
                          style: tt.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: provider.isCloudSynced
                          ? kora.healthyContainer
                          : kora.infoContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: provider.isCloudSynced
                                ? kora.healthy
                                : kora.info,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          provider.isCloudSynced ? 'Online' : 'Offline listo',
                          style: tt.labelSmall?.copyWith(
                            color: provider.isCloudSynced
                                ? kora.healthy
                                : kora.info,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Feed de conversación
            Expanded(
              child: ListView(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: [
                  _WelcomeBubble(onTryExample: _send),
                  const SizedBox(height: 14),
                  for (final entry in entries) ...[
                    _UserBubble(entry: entry),
                    const SizedBox(height: 8),
                    _KoraIntentCard(entry: entry),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),

            // Chips rápidos
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: AppConstants.quickChatChips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final chip = AppConstants.quickChatChips[idx];
                  return ActionChip(
                    label: Text(chip),
                    onPressed: () => _prefillChip(chip),
                    visualDensity: VisualDensity.compact,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Caja de texto inferior
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Ej: "almuerzo 20mil", "uber 14.5k ayer"',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: cs.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: cs.outlineVariant),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: cs.primary, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.secondary,
                        foregroundColor: cs.onSecondary,
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => _send(),
                      child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBubble extends StatelessWidget {
  const _WelcomeBubble({required this.onTryExample});

  final ValueChanged<String> onTryExample;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    const examples = [
      'almuerzo 20mil',
      'uber 14.5k ayer',
      'pague internet 90mil',
      'ahorro vacaciones 300mil',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¡Hola! Anota gastos en 3 segundos ✨',
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Toca un ejemplo para probar o escribe como en WhatsApp:',
            style: tt.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: examples.map((ex) {
              return InkWell(
                onTap: () => onTryExample(ex),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '"$ex"',
                    style: tt.labelMedium?.copyWith(
                      color: cs.onSecondaryContainer,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.entry});

  final ChatEntry entry;

  @override
  Widget build(BuildContext context) {
    final kora = context.koraColors;
    final tt = Theme.of(context).textTheme;
    final isJohn = entry.senderId == MemberProfile.johnRueda.id;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isJohn ? kora.johnContainer : kora.lauraContainer,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(6),
              ),
            ),
            child: Text(
              entry.rawText,
              style: tt.bodyMedium?.copyWith(
                color: isJohn ? kora.johnOnContainer : kora.lauraOnContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        MemberAvatar(memberId: entry.senderId, size: 26),
      ],
    );
  }
}

class _KoraIntentCard extends StatefulWidget {
  const _KoraIntentCard({required this.entry});

  final ChatEntry entry;

  @override
  State<_KoraIntentCard> createState() => _KoraIntentCardState();
}

class _KoraIntentCardState extends State<_KoraIntentCard> {
  bool _pickingCategory = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();
    final entry = widget.entry;
    final intent = entry.intent;

    if (intent is UnrecognizedIntent) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kora.warningContainer,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.help_outline_rounded, color: kora.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                intent.reason,
                style: tt.bodySmall?.copyWith(color: cs.onSurface),
              ),
            ),
          ],
        ),
      );
    }

    // Datos derivados según tipo de intención
    String typeLabel;
    String subtitle;
    IconData iconData;
    Color accentColor;
    String? activeCatId;

    switch (intent) {
      case ExpenseIntent():
        activeCatId = entry.overrideCategoryId ?? intent.suggestedCategoryId;
        final cat = provider.categoryById(activeCatId);
        typeLabel = 'Gasto';
        subtitle = cat?.name ?? 'Otros';
        iconData = AppConstants.iconForName(cat?.iconName ?? 'category');
        accentColor = Color(cat?.colorHex ?? 0xFF10B981);
      case FixedPaymentIntent():
        activeCatId = intent.categoryId;
        typeLabel = 'Pago Fijo';
        subtitle = intent.fixedPaymentName;
        iconData = Icons.bolt_rounded;
        accentColor = cs.tertiary;
      case SavingsContributionIntent():
        typeLabel = 'Ahorro';
        subtitle = intent.goalName ?? 'Alcancía del hogar';
        iconData = Icons.savings_rounded;
        accentColor = cs.tertiary;
      case IncomeIntent():
        typeLabel = 'Ingreso';
        subtitle = 'Ingreso del hogar';
        iconData = Icons.arrow_downward_rounded;
        accentColor = kora.healthy;
      case UnrecognizedIntent():
        return const SizedBox.shrink();
    }

    final dateLabel = KoraDateUtils.relativeDayLabel(intent.dateEpochMillis);

    // Estado confirmado compacto
    if (entry.confirmed) {
      return InkWell(
        onTap: entry.confirmedTransactionId != null
            ? () {
                final tx = provider.transactions
                    .where((t) => t.id == entry.confirmedTransactionId)
                    .firstOrNull;
                if (tx != null) {
                  showTransactionDetailSheet(context, existing: tx);
                }
              }
            : null,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: kora.healthyContainer.withOpacity(0.65),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: kora.healthy, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Guardado · $subtitle · ${CurrencyFormatter.format(intent.amount)}',
                  style: KoraTheme.tabular(tt.titleSmall).copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (entry.confirmedTransactionId != null)
                Icon(Icons.edit_rounded, size: 16, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      );
    }

    // Tarjeta inteligente de confirmación en 1 toque
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        border: Border.all(color: cs.primary.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$typeLabel · $dateLabel',
                  style: tt.labelSmall?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => provider.dismissChatEntry(entry.id),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      intent.description,
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(subtitle, style: tt.bodySmall),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.format(intent.amount),
                style: KoraTheme.tabular(tt.headlineSmall).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (entry.learnedNote != null) ...[
            const SizedBox(height: 8),
            Text(
              '✨ ${entry.learnedNote}',
              style: tt.bodySmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (_pickingCategory && intent is ExpenseIntent) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, idx) {
                  final cat = provider.categories[idx];
                  final isSel = cat.id == activeCatId;
                  return ChoiceChip(
                    selected: isSel,
                    visualDensity: VisualDensity.compact,
                    label: Text(cat.name),
                    onSelected: (_) async {
                      await provider.changeChatEntryCategory(entry, cat.id);
                      setState(() => _pickingCategory = false);
                    },
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 38,
                  child: FilledButton(
                    style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () async {
                      HapticFeedback.lightImpact();
                      await provider.confirmChatEntry(entry);
                    },
                    child: const Text('Confirmar'),
                  ),
                ),
              ),
              if (intent is ExpenseIntent) ...[
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 38,
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () =>
                          setState(() => _pickingCategory = !_pickingCategory),
                      child: const Text('Categoría'),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              SizedBox(
                width: 38,
                height: 38,
                child: IconButton.outlined(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  onPressed: () {
                    showTransactionDetailSheet(
                      context,
                      initialDescription: intent.description,
                      initialAmount: intent.amount,
                      initialCategoryId: activeCatId ?? 'otros',
                      initialType: switch (intent) {
                        IncomeIntent() => TransactionType.income,
                        SavingsContributionIntent() => TransactionType.savings,
                        _ => TransactionType.expense,
                      },
                      initialDate: DateTime.fromMillisecondsSinceEpoch(
                        intent.dateEpochMillis,
                      ),
                      originalChatText: entry.rawText,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
