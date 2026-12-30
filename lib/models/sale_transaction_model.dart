import 'package:flutter/material.dart';

class SaleTransactionModel {
  final String customerName;
  final String initials;
  final Color avatarColor;
  final String date;
  final String productName;
  final String productModel;
  final int qty;
  final String invoiceNo;
  final double itemPrice;
  final IconData productIcon;
  final Color productIconBg;
  final Color productIconColor;

  SaleTransactionModel({
    required this.customerName,
    required this.initials,
    required this.avatarColor,
    required this.date,
    required this.productName,
    required this.productModel,
    required this.qty,
    required this.invoiceNo,
    required this.itemPrice,
    required this.productIcon,
    required this.productIconBg,
    required this.productIconColor,
  });
}