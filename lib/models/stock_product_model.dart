import 'product_model.dart';

/// Model for a single item inside the `data` array of
/// GET /api/product-stock-data-list-current
class StockProductModel {
  final String stockDetailId;
  final String stockId;
  final String makeId;
  final String productId;
  final String modelId;
  final String color;
  final int quantity;
  final int used;
  final double purchasePrice;
  final double salePrice;
  final double totalAmount;
  final String dateAdded;
  final String makeName;
  final String productName;
  final String modelName;
  final double modelPrice;
  final int sold;
  final double totalPrice;
  final double totalDiscount;

  StockProductModel({
    required this.stockDetailId,
    required this.stockId,
    required this.makeId,
    required this.productId,
    required this.modelId,
    required this.color,
    required this.quantity,
    required this.used,
    required this.purchasePrice,
    required this.salePrice,
    required this.totalAmount,
    required this.dateAdded,
    required this.makeName,
    required this.productName,
    required this.modelName,
    required this.modelPrice,
    required this.sold,
    required this.totalPrice,
    required this.totalDiscount,
  });

  /// Quantity still available (API quantity minus sold).
  int get availableQty => quantity - sold;

  factory StockProductModel.fromJson(Map<String, dynamic> json) {
    return StockProductModel(
      stockDetailId: json['stock_detail_id']?.toString() ?? '',
      stockId: json['stock_id']?.toString() ?? '',
      makeId: json['make_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      modelId: json['model_id']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
      quantity: _toInt(json['quantity']),
      used: _toInt(json['used']),
      purchasePrice: _toDouble(json['purchase_price']),
      salePrice: _toDouble(json['sale_price']),
      totalAmount: _toDouble(json['total_amount']),
      dateAdded: json['date_added']?.toString() ?? '',
      makeName: json['make_name']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? '',
      modelName: json['model_name']?.toString().trim() ?? '',
      modelPrice: _toDouble(json['model_price']),
      sold: _toInt(json['sold']),
      totalPrice: _toDouble(json['total_price']),
      totalDiscount: _toDouble(json['total_discount']),
    );
  }

  /// Maps this API item onto the existing [ProductModel] so it can be
  /// rendered directly by the existing [ProductCard] widget without
  /// changing that widget's contract.
  ProductModel toProductModel() {
    return ProductModel(
      name: productName.isEmpty ? 'Unnamed Product' : _titleCase(productName),
      brand: makeName,
      modelNo: modelName,
      qtyLabel: "Qty · $availableQty",
      qty: availableQty,
      purchasePrice: purchasePrice,
      salePrice: salePrice,
      viewCount: sold,
      icon: _iconKeyFor(productName),
    );
  }

  static String _titleCase(String input) {
    return input
        .toLowerCase()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  static String _iconKeyFor(String productName) {
    final p = productName.toLowerCase();
    if (p.contains('fridge') || p.contains('refrigerator') || p.contains('freez')) {
      return 'fridge';
    }
    if (p.contains('washing')) return 'washing';
    if (p.contains('ac') || p.contains('cooler')) return 'ac';
    if (p.contains('led') || p.contains('tv')) return 'led';
    if (p.contains('mobile')) return 'mobile';
    return 'other';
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
