import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cash_entry_model.dart';

class CashEntryCard extends StatelessWidget {
  final CashEntryModel entry;
  final VoidCallback? onTap;
  final VoidCallback? onViewInvoice;

  const CashEntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.onViewInvoice,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final bool isCredit = entry.direction == EntryDirection.credit;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ext.cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: entry.iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(entry.icon, color: entry.iconColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: TextStyle(
                          color: ext.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        entry.subtitle,
                        style: TextStyle(color: ext.textSecondary, fontSize: 12),
                      ),
                      Text(
                        entry.dateTime,
                        style: TextStyle(color: ext.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCredit
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 14,
                          color: isCredit
                              ? const Color(0xFF1FAA6D)
                              : const Color(0xFFE05D44),
                        ),
                        Text(
                          "Rs. ${entry.amount.toStringAsFixed(0)}",
                          style: TextStyle(
                            color: isCredit
                                ? const Color(0xFF1FAA6D)
                                : const Color(0xFFE05D44),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: entry.badgeColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        entry.badgeLabel,
                        style: TextStyle(
                          color: entry.badgeTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (onViewInvoice != null) ...[
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: onViewInvoice,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ext.cardBg == Colors.white
                            ? Colors.grey.shade100
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.visibility_outlined,
                          size: 16, color: ext.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
            if (entry.extraLine != null) ...[
              Divider(height: 20, color: Colors.grey.withOpacity(0.15)),
              Text(
                entry.extraLine!,
                style: TextStyle(color: ext.textSecondary, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}