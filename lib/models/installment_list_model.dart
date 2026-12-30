import 'installment_customer_model.dart';
import 'installment_totals_model.dart';

/// Model for the full response of
/// GET /api/customer-installment-list-all-data-current
class InstallmentListModel {
  final int total;
  final List<InstallmentCustomerModel> customers;
  final InstallmentTotalsModel totals;

  InstallmentListModel({
    required this.total,
    required this.customers,
    required this.totals,
  });

  factory InstallmentListModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};

    final list = (data['saleReport'] as List? ?? [])
        .map((e) => InstallmentCustomerModel.fromJson(
            (e as Map).cast<String, dynamic>()))
        .toList();

    final totalsJson = (data['salesTotal'] as Map?)?.cast<String, dynamic>();

    return InstallmentListModel(
      total: _toInt(json['total']),
      customers: list,
      totals: totalsJson != null
          ? InstallmentTotalsModel.fromJson(totalsJson)
          : InstallmentTotalsModel.empty(),
    );
  }
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
