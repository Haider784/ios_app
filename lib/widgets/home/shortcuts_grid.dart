import 'package:flutter/material.dart';
import 'shortcut_item.dart';

class ShortcutsGrid extends StatelessWidget {
  const ShortcutsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 2.6,
      children: [
        ShortcutItem(
          icon: Icons.local_shipping_rounded,
          label: "Suppliers",
          bgColor: const Color(0xFFE0E4FA),
          iconColor: const Color(0xFF4A5FD6),
          onTap: () {},
        ),
        ShortcutItem(
          icon: Icons.groups_rounded,
          label: "Users",
          bgColor: const Color(0xFFFBE8B8),
          iconColor: const Color(0xFFB8860B),
          onTap: () {},
        ),
        ShortcutItem(
          icon: Icons.swap_horiz_rounded,
          label: "Transactions",
          bgColor: const Color(0xFFD6F0E3),
          iconColor: const Color(0xFF1FAA6D),
          onTap: () {},
        ),
        ShortcutItem(
          icon: Icons.pie_chart_rounded,
          label: "Reports",
          bgColor: const Color(0xFFFAD9D3),
          iconColor: const Color(0xFFE05D44),
          onTap: () {},
        ),
      ],
    );
  }
}