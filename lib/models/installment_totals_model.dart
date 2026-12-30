/// Model for the `data.salesTotal` block returned by
/// GET /api/customer-installment-list-all-data-current
class InstallmentTotalsModel {
  final int totalCustomers;
  final int totalPaidCustomers;
  final int totalUnpaidCustomers;
  final double totalReceivable;
  final double totalReceived;
  final double pendingAmount;
  final double advanceAmount;
  final double totalCharges;
  final double totalRemaining;
  final double totalMonthlyPaid;

  InstallmentTotalsModel({
    required this.totalCustomers,
    required this.totalPaidCustomers,
    required this.totalUnpaidCustomers,
    required this.totalReceivable,
    required this.totalReceived,
    required this.pendingAmount,
    required this.advanceAmount,
    required this.totalCharges,
    required this.totalRemaining,
    required this.totalMonthlyPaid,
  });

  factory InstallmentTotalsModel.empty() => InstallmentTotalsModel(
        totalCustomers: 0,
        totalPaidCustomers: 0,
        totalUnpaidCustomers: 0,
        totalReceivable: 0,
        totalReceived: 0,
        pendingAmount: 0,
        advanceAmount: 0,
        totalCharges: 0,
        totalRemaining: 0,
        totalMonthlyPaid: 0,
      );

  factory InstallmentTotalsModel.fromJson(Map<String, dynamic> json) {
    return InstallmentTotalsModel(
      totalCustomers: _toInt(json['total_customers']),
      totalPaidCustomers: _toInt(json['total_paid_customers']),
      totalUnpaidCustomers: _toInt(json['total_unpaid_customers']),
      totalReceivable: _toDouble(json['total_recieveable']),
      totalReceived: _toDouble(json['total_recieved']),
      pendingAmount: _toDouble(json['pending_amount']),
      advanceAmount: _toDouble(json['advance_amount']),
      totalCharges: _toDouble(json['total_charges']),
      totalRemaining: _toDouble(json['total_remaining']),
      totalMonthlyPaid: _toDouble(json['total_monthly_paid']),
    );
  }
}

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
