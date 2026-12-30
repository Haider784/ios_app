import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../screens/attendance/attendance_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../services/auth_service.dart';
import 'logout_dialog.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Drawer(
      backgroundColor: ext.cardBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(ext),
            const SizedBox(height: 10),
            _menuItem(
              context,
              icon: Icons.home_rounded,
              label: "Home",
              ext: ext,
              onTap: () => _navigate(context, 0),
            ),
            _menuItem(
              context,
              icon: Icons.inventory_2_rounded,
              label: "Stock",
              ext: ext,
              onTap: () => _navigate(context, 1),
            ),
            _menuItem(
              context,
              icon: Icons.shopping_cart_rounded,
              label: "Net Sales",
              ext: ext,
              onTap: () => _navigate(context, 2),
            ),
            _menuItem(
              context,
              icon: Icons.local_shipping_rounded,
              label: "Suppliers",
              ext: ext,
              onTap: () {
                Navigator.pop(context);
                // TODO: navigate to Suppliers screen
              },
            ),
            _menuItem(
              context,
              icon: Icons.groups_rounded,
              label: "Users",
              ext: ext,
              onTap: () {
                Navigator.pop(context);
                // TODO: navigate to Users screen
              },
            ),
            _menuItem(
              context,
              icon: Icons.swap_horiz_rounded,
              label: "Transactions",
              ext: ext,
              onTap: () {
                Navigator.pop(context);
                // TODO: navigate to Transactions screen
              },
            ),
            _menuItem(
              context,
              icon: Icons.pie_chart_rounded,
              label: "Reports",
              ext: ext,
              onTap: () {
                Navigator.pop(context);
                // TODO: navigate to Reports screen
              },
            ),
            _menuItem(
              context,
              icon: Icons.fingerprint_rounded,
              label: "Attendance",
              ext: ext,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AttendanceScreen()),
                );
              },
            ),
            const Spacer(),
            Divider(color: Colors.grey.withOpacity(0.15)),
            _menuItem(
              context,
              icon: Icons.settings_rounded,
              label: "Settings",
              ext: ext,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            _menuItem(
              context,
              icon: Icons.logout_rounded,
              label: "Logout",
              ext: ext,
              iconColor: Colors.redAccent,
              onTap: () => _handleLogout(context),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppThemeExtension ext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navyDark, Color(0xFF1C2540)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.gold, AppColors.goldLight],
              ),
            ),
            child: const Icon(Icons.point_of_sale_rounded,
                color: AppColors.navyDark, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppSession.userName ?? "HaddockSoft",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  AppSession.branchName ?? "POS Admin Panel",
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(
      BuildContext context, {
        required IconData icon,
        required String label,
        required AppThemeExtension ext,
        required VoidCallback onTap,
        Color? iconColor,
      }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primary, size: 22),
      title: Text(
        label,
        style: TextStyle(
          color: ext.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );
  }

  void _navigate(BuildContext context, int index) {
    Navigator.pop(context); // close drawer first
    AppRoutes.handleNavTap(context, index);
  }
  void _handleLogout(BuildContext context) {
    // Capture the ROOT navigator BEFORE closing the drawer,
    // since the drawer's own context becomes invalid once it closes.
    final rootNavigator = Navigator.of(context, rootNavigator: true);

    Navigator.pop(context); // close drawer first

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => LogoutDialog(
        onConfirm: (bool checkOutFirst) async {
          Navigator.pop(dialogContext);
          await AuthService.logout(checkOutFirst: checkOutFirst);
          rootNavigator.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        },
      ),
    );
  }
}