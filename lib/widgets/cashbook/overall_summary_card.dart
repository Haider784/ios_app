import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/cash_book_model.dart';
import 'summary_stat_item.dart';

class OverallSummaryCard extends StatelessWidget {
  final CashBookModel cashBook;

  const OverallSummaryCard({super.key, required this.cashBook});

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
            "OVERALL SUMMARY",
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
              label: "Total Net Sale",
              value: formatRupees(cashBook.totalNetSale),
              valueColor: AppColors.goldLight,
            ),
            SummaryStatItem(
              label: "Total Installment Sale",
              value: formatRupees(cashBook.totalInstallmentSale),
              valueColor: AppColors.goldLight,
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Collection",
              value: formatRupees(cashBook.totalCollection),
              valueColor: const Color(0xFF5FE0C1),
            ),
            SummaryStatItem(
              label: "Total Advance",
              value: formatRupees(cashBook.totalAdvance),
              valueColor: const Color(0xFF5FE0C1),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Processing Fees",
              value: formatRupees(cashBook.totalProcessingFees),
            ),
            SummaryStatItem(
              label: "Total Expense",
              value: formatRupees(cashBook.totalExpense),
              valueColor: const Color(0xFFE88D7C),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Dealer Credit",
              value: formatRupees(cashBook.totalDealerCredit),
            ),
            SummaryStatItem(
              label: "Total Deposit",
              value: formatRupees(cashBook.totalDeposit),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Installment Cust. Refund",
              value: formatRupees(cashBook.installmentCustRefund),
            ),
            SummaryStatItem(
              label: "Net Customer Refund",
              value: formatRupees(cashBook.netCustomerRefund),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Supplier Debit",
              value: formatRupees(cashBook.totalSupplierDebit),
              valueColor: const Color(0xFFE88D7C),
            ),
            SummaryStatItem(
              label: "Total Refund Deposit",
              value: formatRupees(cashBook.totalRefundDeposit),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Loan",
              value: formatRupees(cashBook.totalLoan),
            ),
            SummaryStatItem(
              label: "Total Refund Loan",
              value: formatRupees(cashBook.totalRefundLoan),
            ),
          ]),
          _row([
            SummaryStatItem(
              label: "Total Bank Credit",
              value: formatRupees(cashBook.totalBankCredit),
            ),
            SummaryStatItem(
              label: "Total Bank Debit",
              value: formatRupees(cashBook.totalBankDebit),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: children
            .map((c) => Expanded(child: c))
            .toList(),
      ),
    );
  }
}
