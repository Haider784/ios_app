import 'stock_product_model.dart';

/// Model for the full response of GET /api/product-stock-data-list-current
class StockListModel {
  final int totalRecord;
  final List<StockProductModel> items;
  final int totalItems; // `totals` field in the API
  final int totalQty; // `t_qty` field in the API
  final double totalAmount; // `t_amount` field in the API

  StockListModel({
    required this.totalRecord,
    required this.items,
    required this.totalItems,
    required this.totalQty,
    required this.totalAmount,
  });

  factory StockListModel.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List? ?? [])
        .map((e) => StockProductModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();

    return StockListModel(
      totalRecord: _toInt(json['total_record']),
      items: list,
      totalItems: _toInt(json['totals']),
      totalQty: _toInt(json['t_qty']),
      totalAmount: _toDouble(json['t_amount']),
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
