import 'package:flutter/material.dart';

class DailySaleModel {
  final String customerName;
  final String initials;
  final String dateTime;
  final String saleType; // "Installment", "Net Sale"
  final String productName;
  final String productBrand;
  final String productModel;
  final int viewCount;
  final double total;
  final int qty;
  final double discount;
  final IconData productIcon;
  final Color productIconBg;
  final Color productIconColor;

  DailySaleModel({
    required this.customerName,
    required this.initials,
    required this.dateTime,
    required this.saleType,
    required this.productName,
    required this.productBrand,
    required this.productModel,
    required this.viewCount,
    required this.total,
    required this.qty,
    required this.discount,
    required this.productIcon,
    required this.productIconBg,
    required this.productIconColor,
  });
}