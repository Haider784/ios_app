import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';

class PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) onPageChange;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChange,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    // Build a small window of pages around current page
    final pages = <int>[];
    int start = (currentPage - 1).clamp(1, totalPages);
    int end = (currentPage + 1).clamp(1, totalPages);
    for (int i = start; i <= end; i++) {
      pages.add(i);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _navArrow(Icons.chevron_left_rounded, ext,
            onTap: currentPage > 1 ? () => onPageChange(currentPage - 1) : null),
        const SizedBox(width: 8),
        ...pages.map((p) => _pageChip(p, ext)),
        const SizedBox(width: 8),
        _navArrow(Icons.chevron_right_rounded, ext,
            onTap: currentPage < totalPages ? () => onPageChange(currentPage + 1) : null),
      ],
    );
  }

  Widget _pageChip(int page, AppThemeExtension ext) {
    final bool isActive = page == currentPage;
    return GestureDetector(
      onTap: () => onPageChange(page),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: 36,
        width: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppColors.gold : ext.cardBg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive
              ? []
              : [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
            ),
          ],
        ),
        child: Text(
          "$page",
          style: TextStyle(
            color: isActive ? Colors.white : ext.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _navArrow(IconData icon, AppThemeExtension ext, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        icon,
        color: onTap == null ? Colors.grey.shade300 : ext.textSecondary,
        size: 22,
      ),
    );
  }
}