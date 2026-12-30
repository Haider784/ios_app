/// Model for the nested `customer_grand_total_remaining` object inside the
/// `/api/profit-lose-monthly-data-total` response.
class CustomerGrandTotalRemaining {
  final int totalCustomers;
  final int totalPaidCustomers;
  final int totalUnpaidCustomers;
  final double totalReceiveable;
  final double totalReceived;
  final double pendingAmount;
  final double advanceAmount;
  final double totalCharges;
  final double totalRemaining;
  final double totalMonthlyPaid;

  CustomerGrandTotalRemaining({
    required this.totalCustomers,
    required this.totalPaidCustomers,
    required this.totalUnpaidCustomers,
    required this.totalReceiveable,
    required this.totalReceived,
    required this.pendingAmount,
    required this.advanceAmount,
    required this.totalCharges,
    required this.totalRemaining,
    required this.totalMonthlyPaid,
  });

  factory CustomerGrandTotalRemaining.empty() => CustomerGrandTotalRemaining(
        totalCustomers: 0,
        totalPaidCustomers: 0,
        totalUnpaidCustomers: 0,
        totalReceiveable: 0,
        totalReceived: 0,
        pendingAmount: 0,
        advanceAmount: 0,
        totalCharges: 0,
        totalRemaining: 0,
        totalMonthlyPaid: 0,
      );

  factory CustomerGrandTotalRemaining.fromJson(Map<String, dynamic> json) {
    return CustomerGrandTotalRemaining(
      totalCustomers: _toInt(json['total_customers']),
      totalPaidCustomers: _toInt(json['total_paid_customers']),
      totalUnpaidCustomers: _toInt(json['total_unpaid_customers']),
      totalReceiveable: _toDouble(json['total_recieveable']),
      totalReceived: _toDouble(json['total_recieved']),
      pendingAmount: _toDouble(json['pending_amount']),
      advanceAmount: _toDouble(json['advance_amount']),
      totalCharges: _toDouble(json['total_charges']),
      totalRemaining: _toDouble(json['total_remaining']),
      totalMonthlyPaid: _toDouble(json['total_monthly_paid']),
    );
  }
}

/// Model for the nested `dealers_total` object inside the
/// `/api/profit-lose-monthly-data-total` response.
class DealersTotal {
  final int qty;
  final double debit;
  final double credit;
  final double balance;

  DealersTotal({
    required this.qty,
    required this.debit,
    required this.credit,
    required this.balance,
  });

  factory DealersTotal.empty() =>
      DealersTotal(qty: 0, debit: 0, credit: 0, balance: 0);

  factory DealersTotal.fromJson(Map<String, dynamic> json) {
    return DealersTotal(
      qty: _toInt(json['qty']),
      debit: _toDouble(json['debit']),
      credit: _toDouble(json['credit']),
      balance: _toDouble(json['balance']),
    );
  }
}

/// Model for the full `/api/profit-lose-monthly-data-total` response.
///
/// Unlike some of the other endpoints, this one returns the payload
/// directly at the root (no `status` / `data` wrapper).
class ProfitLossModel {
  final CustomerGrandTotalRemaining customerGrandTotalRemaining;
  final double totalStock;
  final DealersTotal dealersTotal;
  final double totalDealerDebit;
  final double totalLoan;
  final double totalDeposit;
  final double totalBank;
  final double totalCashbook;
  final double totalAssets;
  final double totalUnpaidSupplier;
  final double actualAmount;
  final double totalItemsQtyInstallment;
  final double totalItemsPriceInstallment;
  final double totalItemsQtyNetsale;
  final double totalNetSale;
  final double totalAdvanceAmount;
  final int totalAccountsCreate;
  final double customerGrandTotalPending;
  final double totalCollectionAmount;
  final double totalRefundQty;
  final double totalRefundPrice;
  final double lastMonthClosingBalance;
  final double profitLoss;

  ProfitLossModel({
    required this.customerGrandTotalRemaining,
    required this.totalStock,
    required this.dealersTotal,
    required this.totalDealerDebit,
    required this.totalLoan,
    required this.totalDeposit,
    required this.totalBank,
    required this.totalCashbook,
    required this.totalAssets,
    required this.totalUnpaidSupplier,
    required this.actualAmount,
    required this.totalItemsQtyInstallment,
    required this.totalItemsPriceInstallment,
    required this.totalItemsQtyNetsale,
    required this.totalNetSale,
    required this.totalAdvanceAmount,
    required this.totalAccountsCreate,
    required this.customerGrandTotalPending,
    required this.totalCollectionAmount,
    required this.totalRefundQty,
    required this.totalRefundPrice,
    required this.lastMonthClosingBalance,
    required this.profitLoss,
  });

  factory ProfitLossModel.fromJson(Map<String, dynamic> json) {
    return ProfitLossModel(
      customerGrandTotalRemaining: json['customer_grand_total_remaining']
                  is Map &&
              json['customer_grand_total_remaining'] != null
          ? CustomerGrandTotalRemaining.fromJson(
              (json['customer_grand_total_remaining'] as Map)
                  .cast<String, dynamic>(),
            )
          : CustomerGrandTotalRemaining.empty(),
      totalStock: _toDouble(json['total_stock']),
      dealersTotal: json['dealers_total'] is Map && json['dealers_total'] != null
          ? DealersTotal.fromJson(
              (json['dealers_total'] as Map).cast<String, dynamic>(),
            )
          : DealersTotal.empty(),
      totalDealerDebit: _toDouble(json['total_dealer_debit']),
      totalLoan: _toDouble(json['total_loan']),
      totalDeposit: _toDouble(json['total_deposit']),
      totalBank: _toDouble(json['total_bank']),
      totalCashbook: _toDouble(json['total_cashbook']),
      totalAssets: _toDouble(json['total_assets']),
      totalUnpaidSupplier: _toDouble(json['total_unpaid_supplier']),
      actualAmount: _toDouble(json['actual_amount']),
      totalItemsQtyInstallment: _toDouble(json['total_items_qty_installment']),
      totalItemsPriceInstallment:
          _toDouble(json['total_items_price_Installment']),
      totalItemsQtyNetsale: _toDouble(json['total_items_qty_netsale']),
      totalNetSale: _toDouble(json['total_net_sale']),
      totalAdvanceAmount: _toDouble(json['total_advance_amount']),
      totalAccountsCreate: _toInt(json['total_accounts_create']),
      customerGrandTotalPending: _toDouble(json['customer_grand_total_pending']),
      totalCollectionAmount: _toDouble(json['total_collection_amount']),
      totalRefundQty: _toDouble(json['total_refund_QTY']),
      totalRefundPrice: _toDouble(json['total_refund_price']),
      lastMonthClosingBalance: _toDouble(json['last_month_closing_balance']),
      profitLoss: _toDouble(json['profit_loss']),
    );
  }
}

/// The API sometimes sends numbers as strings (e.g. "609000") and sometimes
/// as real numbers/ints, and some fields can be `null`. These helpers make
/// the parsing tolerant of any of those shapes so the app doesn't crash.
double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
