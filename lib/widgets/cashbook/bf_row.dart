import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class BfRow extends StatelessWidget {
  final double amount;
  final bool isCredit; // true = Rs in green (balance in your favor), false = red

  const BfRow({
    super.key,
    required this.amount,
    this.isCredit = true,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isCredit ? const Color(0xFF1FAA6D) : const Color(0xFFE05D44))
              .withOpacity(0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isCredit ? const Color(0xFF1FAA6D) : const Color(0xFFE05D44))
                      .withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 16,
                  color: isCredit ? const Color(0xFF1FAA6D) : const Color(0xFFE05D44),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "B/F (Brought Forward)",
                style: TextStyle(
                  color: ext.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Text(
            "Rs. ${amount.toStringAsFixed(0)}",
            style: TextStyle(
              color: isCredit ? const Color(0xFF1FAA6D) : const Color(0xFFE05D44),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}