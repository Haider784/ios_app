import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/sale_transaction_model.dart';

class SaleTransactionCard extends StatelessWidget {
  final SaleTransactionModel data;
  final VoidCallback? onPrintTap;
  final VoidCallback? onViewInvoice;

  const SaleTransactionCard({
    super.key,
    required this.data,
    this.onPrintTap,
    this.onViewInvoice,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: data.avatarColor,
                child: Text(
                  data.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.customerName,
                      style: TextStyle(
                        color: ext.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      data.date,
                      style: TextStyle(color: ext.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _statusBadge(),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: ext.cardBg == Colors.white
                  ? Colors.grey.shade50
                  : Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: data.productIconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(data.productIcon, color: data.productIconColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${data.productName} · Qty ${data.qty}",
                        style: TextStyle(
                          color: ext.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        data.productModel,
                        style: TextStyle(color: ext.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.receipt_long_rounded, size: 14, color: Color(0xFF4A5FD6)),
                    const SizedBox(width: 4),
                    Text(
                      data.invoiceNo,
                      style: const TextStyle(
                        color: Color(0xFF4A5FD6),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ITEM PRICE",
                    style: TextStyle(
                      color: ext.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Rs. ${data.itemPrice.toStringAsFixed(0)}",
                    style: TextStyle(
                      color: ext.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (onViewInvoice != null)
                    GestureDetector(
                      onTap: onViewInvoice,
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ext.cardBg == Colors.white
                              ? Colors.grey.shade100
                              : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.visibility_outlined,
                            size: 18, color: ext.textSecondary),
                      ),
                    ),
                  GestureDetector(
                    onTap: onPrintTap,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ext.cardBg == Colors.white
                            ? Colors.grey.shade100
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.print_outlined, size: 18, color: ext.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFD6F0E3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        "Net Sale",
        style: TextStyle(
          color: Color(0xFF1FAA6D),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}