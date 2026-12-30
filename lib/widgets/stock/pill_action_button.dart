import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PillActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color contentColor;
  final bool filled;
  final VoidCallback? onTap;

  const PillActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.contentColor,
    this.filled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: filled ? bgColor : ext.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: filled ? null : Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: contentColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: contentColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}