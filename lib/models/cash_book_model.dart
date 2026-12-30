import 'package:flutter/material.dart';
import 'cash_entry_model.dart';

/// A single row coming from GET /api/cash-book-data-daily (`data` array).
///
/// Important: in this API, `transaction_debit` is the amount that increases
/// the Cash account (money coming IN — sale, installment received, etc.)
/// and `transaction_credit` is the amount that decreases it (money going
/// OUT — expense, supplier payment, etc). Only one of the two is ever > 0
/// on a given row.
class CashBookTransactionModel {
  final String transactionId;
  final String transactionTypeName;
  final String description;
  final String parentName;
  final String accountNumber;
  final String slipNumber;
  final String transactionDate;
  final double debit; // cash IN
  final double credit; // cash OUT
  final String? cashModelName; // e.g. "H32K85FX SMART (1) 53,000;"

  CashBookTransactionModel({
    required this.transactionId,
    required this.transactionTypeName,
    required this.description,
    required this.parentName,
    required this.accountNumber,
    required this.slipNumber,
    required this.transactionDate,
    required this.debit,
    required this.credit,
    this.cashModelName,
  });

  factory CashBookTransactionModel.fromJson(Map<String, dynamic> json) {
    final cash = (json['cash'] as Map?)?.cast<String, dynamic>();
    return CashBookTransactionModel(
      transactionId: (json['transaction_id'] ?? '').toString(),
      transactionTypeName: (json['transaction_type_name'] ?? '').toString(),
      description: (json['transaction_description'] ?? '').toString(),
      parentName: (json['parent_name'] ?? '').toString(),
      accountNumber: (json['child_account_number'] ??
              json['account_number'] ??
              '')
          .toString(),
      slipNumber: (json['slip_number'] ?? '').toString(),
      transactionDate: (json['transaction_date'] ?? '').toString(),
      debit: _toDouble(json['transaction_debit']),
      credit: _toDouble(json['transaction_credit']),
      cashModelName: cash == null ? null : (cash['model_name']?.toString()),
    );
  }

  bool get isInflow => debit > 0;
  double get amount => isInflow ? debit : credit;
}

/// Full parsed response of GET /api/cash-book-data-daily
class CashBookModel {
  final List<CashBookTransactionModel> transactions;
  final double bf; // brought-forward balance from `meta.bf`
  final double totalInstallmentSaleValue;

  CashBookModel({
    required this.transactions,
    required this.bf,
    required this.totalInstallmentSaleValue,
  });

  factory CashBookModel.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List? ?? [])
        .map((e) =>
            CashBookTransactionModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    final meta = (json['meta'] as Map?)?.cast<String, dynamic>() ?? {};

    return CashBookModel(
      transactions: list,
      bf: _toDouble(meta['bf']),
      totalInstallmentSaleValue: _toDouble(meta['total_installment_salevalue']),
    );
  }

  double get totalIn =>
      transactions.where((t) => t.isInflow).fold(0.0, (s, t) => s + t.amount);

  double get totalOut =>
      transactions.where((t) => !t.isInflow).fold(0.0, (s, t) => s + t.amount);

  /// Running cash balance after all of today's transactions: B/F + total in
  /// - total out. This is the "last / closing amount".
  double get closingBalance => bf + totalIn - totalOut;

  // ---------------------------------------------------------------------
  // Category breakdowns for the "Overall Summary" card. The daily cash
  // book endpoint doesn't return these pre-aggregated (aside from
  // `total_installment_salevalue` in meta), so they're derived here by
  // matching each row's `transaction_type_name` against keywords.
  // ---------------------------------------------------------------------

  /// Sum of amounts for rows whose type name contains ANY of [keywords],
  /// optionally skipping rows that contain any of [excludeKeywords].
  double sumByAnyKeyword(List<String> keywords, {List<String> excludeKeywords = const []}) {
    double sum = 0;
    for (final t in transactions) {
      final type = t.transactionTypeName.toLowerCase();
      final matches = keywords.any((k) => type.contains(k));
      final excluded = excludeKeywords.any((k) => type.contains(k));
      if (matches && !excluded) sum += t.amount;
    }
    return sum;
  }

  /// Sum of amounts for rows whose type name contains ALL of [keywords].
  double sumByAllKeywords(List<String> keywords) {
    double sum = 0;
    for (final t in transactions) {
      final type = t.transactionTypeName.toLowerCase();
      if (keywords.every((k) => type.contains(k))) sum += t.amount;
    }
    return sum;
  }

  double get totalNetSale => sumByAnyKeyword(['net sale']);

  double get totalInstallmentSale => totalInstallmentSaleValue > 0
      ? totalInstallmentSaleValue
      : sumByAnyKeyword(['installment sale']);

  double get totalCollection => sumByAnyKeyword(
      ['installment recieved', 'installment received', 'collection']);

  double get totalAdvance => sumByAnyKeyword(['advance']);

  double get totalProcessingFees => sumByAnyKeyword(['processing', 'proc. fee']);

  double get totalExpense => sumByAnyKeyword(['expense']);

  double get totalDealerCredit => sumByAnyKeyword(['dealer']);

  double get totalDeposit =>
      sumByAnyKeyword(['deposit'], excludeKeywords: ['refund']);

  double get installmentCustRefund => sumByAllKeywords(['installment', 'refund']);

  double get netCustomerRefund => sumByAnyKeyword(
      ['refund'],
      excludeKeywords: ['installment', 'loan', 'deposit']);

  double get totalSupplierDebit => sumByAnyKeyword(['supplier']);

  double get totalRefundDeposit => sumByAllKeywords(['refund', 'deposit']);

  double get totalLoan =>
      sumByAnyKeyword(['loan'], excludeKeywords: ['refund']);

  double get totalRefundLoan => sumByAllKeywords(['refund', 'loan']);

  double get totalBankCredit => sumByAllKeywords(['bank', 'credit']);

  double get totalBankDebit => sumByAllKeywords(['bank', 'debit']);
}

/// Converts an API transaction row into the [CashEntryModel] that the
/// existing cashbook UI (CashEntryCard) already knows how to render.
CashEntryModel cashEntryFromTransaction(CashBookTransactionModel t) {
  final style = _styleForType(t.transactionTypeName);
  final title = t.parentName.trim().isNotEmpty
      ? t.parentName.trim()
      : t.transactionTypeName;

  final subtitleParts = <String>[
    t.transactionTypeName,
    if (t.accountNumber.isNotEmpty) "A/C ${t.accountNumber}",
  ];

  final dateTimeText = t.slipNumber.isNotEmpty && t.slipNumber != "0"
      ? "${formatCashBookDate(t.transactionDate)} · #${t.slipNumber}"
      : formatCashBookDate(t.transactionDate);

  return CashEntryModel(
    title: title,
    subtitle: subtitleParts.join(" · "),
    dateTime: dateTimeText,
    amount: t.amount,
    direction: t.isInflow ? EntryDirection.credit : EntryDirection.debit,
    badgeLabel: style.label,
    badgeColor: style.bg,
    badgeTextColor: style.fg,
    icon: style.icon,
    iconBg: style.bg,
    iconColor: style.fg,
    extraLine: t.cashModelName,
  );
}

class _TypeStyle {
  final String label;
  final Color bg;
  final Color fg;
  final IconData icon;
  const _TypeStyle(this.label, this.bg, this.fg, this.icon);
}

/// Maps the API's free-text `transaction_type_name` to a badge + icon,
/// mirroring the look of the previously hard-coded sample data.
_TypeStyle _styleForType(String typeName) {
  final t = typeName.toLowerCase();

  if (t.contains('expense')) {
    return const _TypeStyle("Expense", Color(0xFFFAD9D3), Color(0xFFE05D44),
        Icons.smartphone_rounded);
  }
  if (t.contains('installment')) {
    return const _TypeStyle("Installment", Color(0xFFD6F0E3), Color(0xFF1FAA6D),
        Icons.volunteer_activism_rounded);
  }
  if (t.contains('processing') || t.contains('fee')) {
    return const _TypeStyle("Proc. Fee", Color(0xFFE0E4FA), Color(0xFF4A5FD6),
        Icons.description_rounded);
  }
  if (t.contains('advance')) {
    return const _TypeStyle("Advance", Color(0xFFFBE8B8), Color(0xFFB8860B),
        Icons.visibility_rounded);
  }
  if (t.contains('supplier')) {
    return const _TypeStyle("Supplier", Color(0xFFE7E0FA), Color(0xFF7A5FD6),
        Icons.apartment_rounded);
  }
  if (t.contains('net sale') || t.contains('sale')) {
    return const _TypeStyle("Sale", Color(0xFFD8ECE3), Color(0xFF1FAA6D),
        Icons.point_of_sale_rounded);
  }
  if (t.contains('deposit')) {
    return const _TypeStyle("Deposit", Color(0xFFD6F0E3), Color(0xFF1FAA6D),
        Icons.savings_rounded);
  }
  if (t.contains('loan')) {
    return const _TypeStyle("Loan", Color(0xFFFAD9D3), Color(0xFFE05D44),
        Icons.account_balance_rounded);
  }
  if (t.contains('bank')) {
    return const _TypeStyle("Bank", Color(0xFFE0E4FA), Color(0xFF4A5FD6),
        Icons.account_balance_wallet_rounded);
  }
  if (t.contains('refund')) {
    return const _TypeStyle("Refund", Color(0xFFFAD9D3), Color(0xFFE05D44),
        Icons.replay_rounded);
  }
  return const _TypeStyle("Other", Color(0xFFE0E4FA), Color(0xFF4A5FD6),
      Icons.receipt_long_rounded);
}

/// Converts "2026-08-09 00:44:37" -> "09 Aug 2026, 12:44am"
String formatCashBookDate(String raw) {
  try {
    final parts = raw.split(' ');
    if (parts.length < 2) return raw;
    final dateSegments = parts[0].split('-');
    final timeSegments = parts[1].split(':');
    if (dateSegments.length != 3 || timeSegments.length < 2) return raw;

    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    final year = dateSegments[0];
    final month = int.tryParse(dateSegments[1]) ?? 1;
    final day = dateSegments[2];

    int hour = int.tryParse(timeSegments[0]) ?? 0;
    final minute = timeSegments[1];
    final isPm = hour >= 12;
    hour = hour % 12;
    if (hour == 0) hour = 12;

    return "$day ${months[(month - 1).clamp(0, 11)]} $year, "
        "$hour:$minute${isPm ? 'pm' : 'am'}";
  } catch (_) {
    return raw;
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}
