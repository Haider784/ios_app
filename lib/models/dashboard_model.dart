/// Model for the "installments" nested object inside the dashboard response.
class InstallmentsSummary {
  final int totalCustomers;
  final int totalPaidCustomers;
  final int totalUnpaidCustomers;
  final int totalMonthly;
  final int totalMonthlyPaid;
  final int totalMonthlyUnpaid;

  InstallmentsSummary({
    required this.totalCustomers,
    required this.totalPaidCustomers,
    required this.totalUnpaidCustomers,
    required this.totalMonthly,
    required this.totalMonthlyPaid,
    required this.totalMonthlyUnpaid,
  });

  factory InstallmentsSummary.fromJson(Map<String, dynamic> json) {
    return InstallmentsSummary(
      totalCustomers: _toInt(json['total_customers']),
      totalPaidCustomers: _toInt(json['total_paid_customers']),
      totalUnpaidCustomers: _toInt(json['total_unpaid_customers']),
      totalMonthly: _toInt(json['total_monthly']),
      totalMonthlyPaid: _toInt(json['total_monthly_paid']),
      totalMonthlyUnpaid: _toInt(json['total_monthly_unpaid']),
    );
  }
}

/// Model for the full `/api/dashboard` response payload (the `data` object).
class DashboardModel {
  final bool openingBalanceStatus;
  final double totalNetSales;
  final int totalNetSalesQty;
  final double totalInstallmentSales;
  final double totalStock;
  final int totalStockQty;
  final InstallmentsSummary installments;
  final double monthlyInstallments;
  final int totalAccountCreated;
  final double monthlyExpense;
  final double advance;
  final double totalInstallmentQty;
  final double totalInstallmentQtyPrice;

  DashboardModel({
    required this.openingBalanceStatus,
    required this.totalNetSales,
    required this.totalNetSalesQty,
    required this.totalInstallmentSales,
    required this.totalStock,
    required this.totalStockQty,
    required this.installments,
    required this.monthlyInstallments,
    required this.totalAccountCreated,
    required this.monthlyExpense,
    required this.advance,
    required this.totalInstallmentQty,
    required this.totalInstallmentQtyPrice,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      openingBalanceStatus: json['opening_balance_status'] == true,
      totalNetSales: _toDouble(json['total_net_sales']),
      totalNetSalesQty: _toInt(json['total_net_sales_qty']),
      totalInstallmentSales: _toDouble(json['total_installment_sales']),
      totalStock: _toDouble(json['total_stock']),
      totalStockQty: _toInt(json['total_stock_qty']),
      installments: InstallmentsSummary.fromJson(
        (json['installments'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      monthlyInstallments: _toDouble(json['monthly_installments']),
      totalAccountCreated: _toInt(json['total_account_creat']),
      monthlyExpense: _toDouble(json['monthly_expense']),
      advance: _toDouble(json['advance']),
      totalInstallmentQty: _toDouble(json['total_installment_qty']),
      totalInstallmentQtyPrice: _toDouble(json['total_installment_qty_price']),
    );
  }
}

/// The API sometimes sends numbers as strings (e.g. "609000") and sometimes
/// as real numbers/ints (e.g. total_stock_qty: 175). These helpers make the
/// parsing tolerant of either shape so the app doesn't crash on type changes.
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
