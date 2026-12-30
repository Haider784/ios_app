/// Model for a single entry inside `data.saleReport[]` returned by
/// GET /api/customer-installment-list-all-data-current
class InstallmentCustomerModel {
  final String customerId;
  final String accountNumber;
  final String childAccountNumber;
  final String invoiceNo;
  final String customerName;
  final String customerCnic;
  final String customerPhone;

  /// Name of the salesman/seller who made this sale. The API sometimes
  /// returns `null` for older/system-generated records.
  final String sellerName;

  final double totalAmount;
  final double carryingCharges;
  final double advanceAmount;
  final String totalMonths;
  final double monthlyInstalment;

  /// Amount already collected in installments so far.
  final double totalPaid;

  final int pendingInstallmentsCount;
  final double pendingAmount;
  final double remainingAmount;

  /// Raw status coming from the API: "paid" or "unpaid".
  final String status;
  final String dateAdded;

  InstallmentCustomerModel({
    required this.customerId,
    required this.accountNumber,
    required this.childAccountNumber,
    required this.invoiceNo,
    required this.customerName,
    required this.customerCnic,
    required this.customerPhone,
    required this.sellerName,
    required this.totalAmount,
    required this.carryingCharges,
    required this.advanceAmount,
    required this.totalMonths,
    required this.monthlyInstalment,
    required this.totalPaid,
    required this.pendingInstallmentsCount,
    required this.pendingAmount,
    required this.remainingAmount,
    required this.status,
    required this.dateAdded,
  });

  bool get isPaid => status.trim().toLowerCase() == 'paid';

  /// The API does not send an explicit "fresh vs regular" flag per
  /// customer (the `type` field only exists as an unused filter param on
  /// the request). We derive it instead: a customer with no installment
  /// activity recorded yet (nothing paid, nothing pending) is a *fresh*
  /// account that hasn't started its installment cycle; everything else
  /// is a *regular*, already-running account.
  bool get isFresh => totalPaid == 0 && pendingInstallmentsCount == 0;

  String get typeLabel => isFresh ? "Fresh" : "Regular";

  String get initials {
    final parts = customerName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return "?";
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  /// "A/C 393" — uses the child account number (this is the number the
  /// business actually treats as the customer's account number for
  /// installment records), not the parent `account_number`.
  String get accountInfo => "A/C $childAccountNumber";

  factory InstallmentCustomerModel.fromJson(Map<String, dynamic> json) {
    return InstallmentCustomerModel(
      customerId: json['customer_id']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
      childAccountNumber: json['child_account_number']?.toString() ?? '',
      invoiceNo: json['invoice_no']?.toString() ?? '',
      customerName: json['customer_name']?.toString().trim() ?? '',
      customerCnic: json['customer_cnic']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      sellerName: json['seller_name']?.toString().trim() ?? '',
      totalAmount: _toDouble(json['total_amount']),
      carryingCharges: _toDouble(json['carrying_charges']),
      advanceAmount: _toDouble(json['advance_amount']),
      totalMonths: json['total_months']?.toString() ?? '',
      monthlyInstalment: _toDouble(json['monthly_instalment']),
      totalPaid: _toDouble(json['total_paid']),
      pendingInstallmentsCount: _toInt(json['pending_installments']),
      pendingAmount: _toDouble(json['pending_amount']),
      remainingAmount: _toDouble(json['remainig_amount']),
      status: json['status']?.toString() ?? '',
      dateAdded: json['date_added']?.toString() ?? '',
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
