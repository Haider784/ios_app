import 'package:flutter/material.dart';

enum EntryDirection { credit, debit }

class CashEntryModel {
  final String title;
  final String subtitle;
  final String dateTime;
  final double amount;
  final EntryDirection direction;
  final String badgeLabel;
  final Color badgeColor;
  final Color badgeTextColor;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String? extraLine; // e.g. "SMART 20 4\\64 · (1) Rs. 34,000"

  CashEntryModel({
    required this.title,
    required this.subtitle,
    required this.dateTime,
    required this.amount,
    required this.direction,
    required this.badgeLabel,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.extraLine,
  });
}