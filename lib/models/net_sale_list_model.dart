import 'package:flutter/material.dart';

/// A single product line inside a sale slip.
class SaleProductModel {
  final String productName;
  final String modelName;
  final String makeName;
  final int quantity;
  final double pricePerItem;
  final double totalPrice;

  SaleProductModel({
    required this.productName,
    required this.modelName,
    required this.makeName,
    required this.quantity,
    required this.pricePerItem,
    required this.totalPrice,
  });

  factory SaleProductModel.fromJson(Map<String, dynamic> json) {
    return SaleProductModel(
      productName: (json['product_name'] ?? '').toString(),
      modelName: (json['model_name'] ?? '').toString(),
      makeName: (json['make_name'] ?? '').toString(),
      quantity: _toInt(json['quantity']),
      pricePerItem: _toDouble(json['price_per_item']),
      totalPrice: _toDouble(json['total_price']),
    );
  }
}

/// A single sale slip/invoice, as returned by the API. May contain more
/// than one product.
class SaleSlipModel {
  final String slipNo;
  final String dateAdded;
  final String customerName;
  final String customerId;
  final String orderId;
  final int quantity;
  final double itemsPrice;
  final List<SaleProductModel> products;

  SaleSlipModel({
    required this.slipNo,
    required this.dateAdded,
    required this.customerName,
    required this.customerId,
    required this.orderId,
    required this.quantity,
    required this.itemsPrice,
    required this.products,
  });

  factory SaleSlipModel.fromJson(Map<String, dynamic> json) {
    final products = (json['sale_products'] as List? ?? [])
        .map((e) => SaleProductModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();

    return SaleSlipModel(
      slipNo: (json['slip_no'] ?? '').toString(),
      dateAdded: (json['date_added'] ?? '').toString(),
      customerName: (json['customer_name'] ?? '').toString(),
      customerId: (json['customer_id'] ?? '').toString(),
      orderId: (json['order_id'] ?? '').toString(),
      quantity: _toInt(json['quantity']),
      itemsPrice: _toDouble(json['items_price']),
      products: products,
    );
  }
}

/// Full parsed response of GET /api/net-sale-data-list-monthly
class NetSaleListModel {
  final int total;
  final String startDate;
  final String endDate;
  final List<SaleSlipModel> slips;

  NetSaleListModel({
    required this.total,
    required this.startDate,
    required this.endDate,
    required this.slips,
  });

  factory NetSaleListModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    final slips = (data['sales'] as List? ?? [])
        .map((e) => SaleSlipModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();

    return NetSaleListModel(
      total: _toInt(json['total']),
      startDate: (data['startDate'] ?? '').toString(),
      endDate: (data['endDate'] ?? '').toString(),
      slips: slips,
    );
  }

  /// Total quantity of items sold across all slips.
  int get totalQty => slips.fold(0, (sum, s) => sum + s.quantity);

  /// Total sale amount across all slips.
  double get totalAmount => slips.fold(0.0, (sum, s) => sum + s.itemsPrice);
}

/// Returns 1-2 letter initials from a customer's name, e.g. "Talha Rasheed" -> "TR".
String initialsFromName(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return "?";
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}

/// Converts "2026-08-05 14:10:59" -> "05 Aug 2026"
String formatSlipDate(String raw) {
  try {
    final datePart = raw.split(' ').first;
    final segments = datePart.split('-');
    if (segments.length != 3) return raw;
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    final year = segments[0];
    final month = int.tryParse(segments[1]) ?? 1;
    final day = segments[2];
    return "$day ${months[(month - 1).clamp(0, 11)]} $year";
  } catch (_) {
    return raw;
  }
}

IconData iconForProduct(String productName) {
  final p = productName.toLowerCase();
  if (p.contains('fridge') || p.contains('freezer')) return Icons.kitchen_rounded;
  if (p.contains('wash')) return Icons.local_laundry_service_rounded;
  if (p.contains('ac') || p.contains('air')) return Icons.ac_unit_rounded;
  if (p.contains('led') || p.contains('tv')) return Icons.tv_rounded;
  if (p.contains('mobile') || p.contains('phone')) return Icons.smartphone_rounded;
  if (p.contains('woofer') || p.contains('speaker')) return Icons.speaker_rounded;
  if (p.contains('fan') || p.contains('cooler')) return Icons.air_rounded;
  return Icons.devices_other_rounded;
}

Color iconBgForProduct(String productName) {
  final p = productName.toLowerCase();
  if (p.contains('fridge') || p.contains('freezer')) return const Color(0xFFFAD9D3);
  if (p.contains('wash')) return const Color(0xFFE0E4FA);
  if (p.contains('ac') || p.contains('air')) return const Color(0xFFFAD9D3);
  if (p.contains('led') || p.contains('tv')) return const Color(0xFFD8ECE3);
  if (p.contains('mobile') || p.contains('phone')) return const Color(0xFFE3E0FA);
  if (p.contains('woofer') || p.contains('speaker')) return const Color(0xFFE3E0FA);
  if (p.contains('fan') || p.contains('cooler')) return const Color(0xFFFBE8B8);
  return Colors.grey.shade200;
}

Color iconColorForProduct(String productName) {
  final p = productName.toLowerCase();
  if (p.contains('fridge') || p.contains('freezer')) return const Color(0xFFE05D44);
  if (p.contains('wash')) return const Color(0xFF4A5FD6);
  if (p.contains('ac') || p.contains('air')) return const Color(0xFFE05D44);
  if (p.contains('led') || p.contains('tv')) return const Color(0xFF1FAA6D);
  if (p.contains('mobile') || p.contains('phone')) return const Color(0xFF6C4AD6);
  if (p.contains('woofer') || p.contains('speaker')) return const Color(0xFF6C4AD6);
  if (p.contains('fan') || p.contains('cooler')) return const Color(0xFFB8860B);
  return Colors.grey.shade700;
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
