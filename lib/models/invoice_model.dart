import 'package:flutter/material.dart';
import '../core/session/app_session.dart';
import 'cash_book_model.dart';
import 'net_sale_list_model.dart';
import 'sale_transaction_model.dart';

/// Falls back to the branch name that came from the login/branch-select
/// API (see [AppSession]) whenever no explicit shopName is passed in,
/// so invoices always show the logged-in user's own branch instead of
/// a hardcoded shop name.
String _resolveShopName(String? shopName) {
  if (shopName != null && shopName.isNotEmpty) return shopName;
  if (AppSession.branchName != null && AppSession.branchName!.isNotEmpty) {
    return AppSession.branchName!;
  }
  return "Sultan Electronics";
}

/// A single product/line item shown inside an invoice.
class InvoiceLineItem {
  final String name;
  final String subtitle;
  final int qty;
  final double totalPrice;

  InvoiceLineItem({
    required this.name,
    this.subtitle = '',
    required this.qty,
    required this.totalPrice,
  });
}

/// Which way the money moved. Drives the green/red color of the amount
/// and the default title shown on the invoice/receipt.
enum InvoiceDirection { credit, debit }

/// Generic, UI-agnostic invoice/receipt data. Built from whichever real
/// model (sale slip, cashbook transaction, dummy sale transaction) the
/// user tapped "view invoice" on, then handed to InvoiceViewScreen and
/// InvoicePdfService so both the on-screen card and the shared/downloaded
/// PDF always show exactly the same data.
class InvoiceModel {
  final String invoiceNo;
  final String transactionType; // e.g. "Net Sale", "Expense", "Installment"
  final String dateTime;
  final double amount;
  final InvoiceDirection direction;

  final String fromLabel;
  final String fromName;
  final String fromSub;

  final String toLabel;
  final String toName;
  final String toSub;

  final String referenceNumber;
  final List<InvoiceLineItem> items;
  final String? note;

  const InvoiceModel({
    required this.invoiceNo,
    required this.transactionType,
    required this.dateTime,
    required this.amount,
    required this.direction,
    required this.fromLabel,
    required this.fromName,
    required this.fromSub,
    required this.toLabel,
    required this.toName,
    required this.toSub,
    required this.referenceNumber,
    this.items = const [],
    this.note,
  });

  String get statusTitle =>
      direction == InvoiceDirection.credit ? "Payment Received" : "Payment Made";

  /// Builds an invoice from a net-sale slip (one invoice, possibly many
  /// products).
  factory InvoiceModel.fromSaleSlip(
    SaleSlipModel slip, {
    String? shopName,
  }) {
    final resolvedShopName = _resolveShopName(shopName);
    return InvoiceModel(
      invoiceNo: slip.slipNo,
      transactionType: "Net Sale",
      dateTime: formatSlipDate(slip.dateAdded),
      amount: slip.itemsPrice,
      direction: InvoiceDirection.credit,
      fromLabel: "Customer",
      fromName: slip.customerName,
      fromSub: slip.customerId.isNotEmpty ? "ID: ${slip.customerId}" : "",
      toLabel: "Received By",
      toName: resolvedShopName,
      toSub: "Order #${slip.orderId}",
      referenceNumber: slip.slipNo,
      items: slip.products
          .map((p) => InvoiceLineItem(
                name: p.productName,
                subtitle: p.modelName,
                qty: p.quantity,
                totalPrice: p.totalPrice,
              ))
          .toList(),
    );
  }

  /// Builds an invoice from a single cashbook transaction row (expense,
  /// installment received, deposit, refund, etc).
  factory InvoiceModel.fromCashEntry(
    CashBookTransactionModel t, {
    String? shopName,
  }) {
    final resolvedShopName = _resolveShopName(shopName);
    final isInflow = t.isInflow;
    return InvoiceModel(
      invoiceNo: t.slipNumber.isNotEmpty && t.slipNumber != "0"
          ? t.slipNumber
          : t.transactionId,
      transactionType: t.transactionTypeName.isNotEmpty
          ? t.transactionTypeName
          : "Transaction",
      dateTime: formatCashBookDate(t.transactionDate),
      amount: t.amount,
      direction: isInflow ? InvoiceDirection.credit : InvoiceDirection.debit,
      fromLabel: isInflow ? "Received From" : "Paid By",
      fromName: isInflow
          ? (t.parentName.isNotEmpty ? t.parentName : t.transactionTypeName)
          : resolvedShopName,
      fromSub: t.accountNumber.isNotEmpty ? "A/C ${t.accountNumber}" : "",
      toLabel: isInflow ? "Received By" : "Paid To",
      toName: isInflow
          ? resolvedShopName
          : (t.parentName.isNotEmpty ? t.parentName : t.transactionTypeName),
      toSub: "",
      referenceNumber: t.transactionId,
      items: t.cashModelName == null
          ? const []
          : [
              InvoiceLineItem(
                name: t.cashModelName!,
                qty: 1,
                totalPrice: t.amount,
              ),
            ],
      note: t.description.isNotEmpty ? t.description : null,
    );
  }

  /// Builds an invoice from the dummy/legacy sale-transaction card model.
  factory InvoiceModel.fromSaleTransaction(
    SaleTransactionModel data, {
    String? shopName,
  }) {
    return InvoiceModel(
      invoiceNo: data.invoiceNo,
      transactionType: "Net Sale",
      dateTime: data.date,
      amount: data.itemPrice,
      direction: InvoiceDirection.credit,
      fromLabel: "Customer",
      fromName: data.customerName,
      fromSub: "",
      toLabel: "Received By",
      toName: _resolveShopName(shopName),
      toSub: "",
      referenceNumber: data.invoiceNo,
      items: [
        InvoiceLineItem(
          name: data.productName,
          subtitle: data.productModel,
          qty: data.qty,
          totalPrice: data.itemPrice,
        ),
      ],
    );
  }

  Color get amountColor => direction == InvoiceDirection.credit
      ? const Color(0xFF1FAA6D)
      : const Color(0xFFE05D44);
}
