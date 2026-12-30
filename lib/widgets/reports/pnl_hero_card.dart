import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PnlHeroCard extends StatelessWidget {
  final String amount;
  final String actualAmount;
  final String netBalance;

  const PnlHeroCard({
    super.key,
    required this.amount,
    required this.actualAmount,
    required this.netBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navyDark, Color(0xFF12332E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDark.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up_rounded,
                  color: Color(0xFF5FE0C1), size: 16),
              const SizedBox(width: 6),
              Text(
                "Profit & Loss",
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              color: Color(0xFF5FE0C1),
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _subValue("Actual amount", actualAmount, AppColors.goldLight)),
              Expanded(child: _subValue("Net balance", netBalance, AppColors.goldLight)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _subValue(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}