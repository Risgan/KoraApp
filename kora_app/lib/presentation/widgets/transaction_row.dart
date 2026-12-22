import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_colors.dart';
import '../../core/theme/kora_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/models/models.dart';
import 'member_avatar.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    required this.category,
    this.onTap,
  });

  final Transaction transaction;
  final Category? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kora = context.koraColors;
    final textTheme = Theme.of(context).textTheme;

    final isIncome = transaction.type == TransactionType.income;
    final isSavings = transaction.type == TransactionType.savings;

    final catColor = isSavings
        ? cs.tertiary
        : isIncome
            ? kora.healthy
            : Color(category?.colorHex ?? 0xFF64748B);

    final iconData = isSavings
        ? Icons.savings_rounded
        : isIncome
            ? Icons.arrow_downward_rounded
            : AppConstants.iconForName(category?.iconName ?? 'category');

    final subtitleLeft = isSavings
        ? 'Ahorro'
        : isIncome
            ? 'Ingreso'
            : (category?.name ?? 'Otros');

    final dateLabel =
        KoraDateUtils.relativeDayLabel(transaction.dateEpochMillis);

    final amountStr = isIncome
        ? CurrencyFormatter.format(transaction.amount, showPlus: true)
        : isSavings
            ? CurrencyFormatter.format(transaction.amount)
            : CurrencyFormatter.format(-transaction.amount);

    final amountColor = isIncome
        ? kora.healthy
        : isSavings
            ? cs.tertiary
            : cs.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: catColor.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(iconData, color: catColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '$subtitleLeft · $dateLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 6),
                      MemberAvatar(
                        memberId: transaction.recordedBy,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amountStr,
              style: KoraTheme.tabular(textTheme.titleSmall).copyWith(
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
