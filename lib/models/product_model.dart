class ProductModel {
  final String name;
  final String brand;
  final String modelNo;

  /// Single tag shown on the card, e.g. "Qty · 12".
  final String qtyLabel;

  /// Final quantity (API quantity - sold), used to compute [total].
  final int qty;

  final double purchasePrice;
  final double salePrice;
  final int viewCount;
  final String icon; // used to pick icon in UI layer

  ProductModel({
    required this.name,
    required this.brand,
    required this.modelNo,
    required this.qtyLabel,
    required this.qty,
    required this.purchasePrice,
    required this.salePrice,
    required this.viewCount,
    required this.icon,
  });

  /// Final qty * purchase price, shown as "TOTAL" on the card.
  double get total => qty * purchasePrice;
}
