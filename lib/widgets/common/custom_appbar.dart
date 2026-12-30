import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
// import 'theme_provider';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;
  final String userInitials;
  final bool isDarkMode;
  final VoidCallback onThemeToggle;
  final VoidCallback? onProfileTap;
  final VoidCallback? onMenuTap;
  final VoidCallback? onRefreshTap;
  final bool isRefreshing;

  const CustomAppbar({
    super.key,
    required this.userName,
    required this.userInitials,
    required this.isDarkMode,
    required this.onThemeToggle,
    this.onProfileTap,
    this.onMenuTap,
    this.onRefreshTap,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            GestureDetector(
              onTap: onMenuTap,
              child: Container(
                height: 42,
                width: 42,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: ext.cardBg,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.menu_rounded, color: ext.textPrimary, size: 20),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome back",
                    style: TextStyle(color: ext.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userName,
                    style: TextStyle(
                      color: ext.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                if (onRefreshTap != null) ...[
                  _refreshButton(ext),
                  const SizedBox(width: 10),
                ],
                _themeToggleButton(ext),
                const SizedBox(width: 10),
                _profileAvatar(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _refreshButton(AppThemeExtension ext) {
    return GestureDetector(
      onTap: isRefreshing ? null : onRefreshTap,
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: ext.cardBg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: isRefreshing
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.gold,
                ),
              )
            : Icon(Icons.refresh_rounded, color: AppColors.gold, size: 20),
      ),
    );
  }

  Widget _themeToggleButton(AppThemeExtension ext) {
    return GestureDetector(
      onTap: onThemeToggle,
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: ext.cardBg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          color: AppColors.gold,
          size: 20,
        ),
      ),
    );
  }

  Widget _profileAvatar() {
    return GestureDetector(
      onTap: onProfileTap,
      child: Container(
        height: 42,
        width: 42,
        decoration: const BoxDecoration(
          color: Color(0xFF0F7A5F),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          userInitials,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80);
}