import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/daily_sale_model.dart';

class DailySaleCard extends StatelessWidget {
  final DailySaleModel data;
  final VoidCallback? onTap;

  const DailySaleCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                  backgroundColor: const Color(0xFF4A5FD6),
                  child: Text(
                    data.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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
                        data.dateTime,
                        style: TextStyle(color: ext.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE8B8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    data.saleType,
                    style: const TextStyle(
                      color: Color(0xFFB8860B),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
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
                          "${data.productName} · ${data.productBrand}",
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
                      const Icon(Icons.remove_red_eye_outlined, size: 14, color: Color(0xFF4A5FD6)),
                      const SizedBox(width: 4),
                      Text(
                        "${data.viewCount}",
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
                      "TOTAL",
                      style: TextStyle(
                        color: ext.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Rs. ${data.total.toStringAsFixed(0)}",
                      style: TextStyle(
                        color: ext.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  "Qty ${data.qty} · Disc. Rs.${data.discount.toStringAsFixed(0)}",
                  style: TextStyle(color: ext.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}