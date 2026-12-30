import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class MonthlySaleSummaryCard extends StatelessWidget {
  final String today;
  final String monthly;
  final String yearly;

  const MonthlySaleSummaryCard({
    super.key,
    required this.today,
    required this.monthly,
    required this.yearly,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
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
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFFBE8B8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.show_chart_rounded,
                    color: Color(0xFFB8860B), size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                "This Month Sale",
                style: TextStyle(
                  color: ext.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _row(ext, "Today", today),
          Divider(height: 20, color: Colors.grey.withOpacity(0.15)),
          _row(ext, "Monthly", monthly),
          Divider(height: 20, color: Colors.grey.withOpacity(0.15)),
          _row(ext, "Yearly", yearly),
        ],
      ),
    );
  }

  Widget _row(AppThemeExtension ext, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: ext.textSecondary, fontSize: 13)),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFB8860B),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}