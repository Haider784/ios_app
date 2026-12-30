import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/installment_totals_model.dart';
import '../cashbook/summary_stat_item.dart';

class GrandTotalsCard extends StatelessWidget {
  final InstallmentTotalsModel totals;

  const GrandTotalsCard({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navyDark,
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
          Text(
            "GRAND TOTALS",
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 16),
          _row([
            SummaryStatItem(
              label: "Total Advance",
              value: formatRupees(totals.advanceAmount),
              valueColor: AppColors.goldLight,
            ),
            SummaryStatItem(
              label: "Total Monthly Paid",
              value: formatRupees(totals.totalMonthlyPaid),
              valueColor: const Color(0xFF5FE0C1),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Received",
              value: formatRupees(totals.totalReceived),
              valueColor: const Color(0xFF5FE0C1),
            ),
            SummaryStatItem(
              label: "Total Pending",
              value: formatRupees(totals.pendingAmount),
              valueColor: const Color(0xFFE88D7C),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Remaining",
              value: formatRupees(totals.totalRemaining),
              valueColor: AppColors.goldLight,
            ),
            SummaryStatItem(
              label: "Paid / Unpaid",
              value: "${totals.totalPaidCustomers} / ${totals.totalUnpaidCustomers}",
              valueColor: Colors.white,
            ),
          ]),
          Divider(height: 28, color: Colors.white.withOpacity(0.1)),
          Text(
            "Grand Total Receivable",
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupees(totals.totalReceivable),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: children.map((c) => Expanded(child: c)).toList()),
    );
  }
}
