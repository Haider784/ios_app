import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/custom_appbar.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/home/stock_value_card.dart';
import '../../widgets/home/quick_action_button.dart';
import '../../widgets/home/monthly_stat_card.dart';
import '../../widgets/home/shortcuts_grid.dart';
import '../../providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';
import '../attendance/attendance_screen.dart';
import '../cashbook/cashbook_screen.dart';
import '../installment/installment_report_screen.dart';
import '../reports/profit_loss_screen.dart';
import '../reports/daily_report_screen.dart';
import '../sales/net_sales_screen.dart';
import '../stock/stock_screen.dart';
import '../../core/routes/app_routes.dart';
import '../../models/dashboard_model.dart';
import '../../services/attendance_service.dart';
import '../../services/background_location_service.dart';
import '../../services/dashboard_service.dart';
import '../../core/utils/formatters.dart';
import '../../core/session/app_session.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// str_replace_new:
class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;

  DashboardModel? _dashboard;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        BackgroundLocationService.requestPostLoginPermissionsIfNeeded(context);
      }
    });
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      // Sync live attendance state alongside dashboard stats
      if (AppSession.isLoggedIn) {
        try {
          await AttendanceService.fetchStatus();
        } catch (_) {}
      }
      final dashboard = await DashboardService.fetchDashboard();
      if (!mounted) return;
      setState(() {
        _dashboard = dashboard;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _onNavTap(int index) {
    if (index == _currentIndex) return; // already on this screen
    AppRoutes.handleNavTap(context, index);
  }

  /// Name of the currently logged-in user (falls back to a default if
  /// session isn't populated for some reason).
  String get _loggedInUserName {
    final name = AppSession.userName?.trim();
    return (name == null || name.isEmpty) ? "Guest" : name;
  }

  /// Two-letter initials derived from the logged-in user's name, e.g.
  /// "Talha" -> "T", "Talha Rasheed" -> "TR".
  String get _loggedInUserInitials {
    final parts = _loggedInUserName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return "?";
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),
      appBar: CustomAppbar(
        userName: _loggedInUserName,
        userInitials: _loggedInUserInitials,
        isDarkMode: ThemeProvider.isDark,
        onThemeToggle: () {
          ThemeProvider.toggleTheme();
          setState(() {});
        },
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
        onRefreshTap: _loadDashboard,
        isRefreshing: _isLoading,
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Attendance Banner (Synced with Web POS)
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AttendanceScreen()),
                );
                if (mounted) setState(() {});
              },
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 14, bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppSession.isCheckedIn
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppSession.isCheckedIn
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      AppSession.isCheckedIn
                          ? Icons.verified_user_rounded
                          : Icons.access_time_filled_rounded,
                      color: AppSession.isCheckedIn
                          ? const Color(0xFF059669)
                          : const Color(0xFFD97706),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppSession.isCheckedIn
                                ? 'Checked In (${AppSession.checkInTimeFormatted})'
                                : 'Not Checked In',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppSession.isCheckedIn
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                          Text(
                            AppSession.branchName ?? 'Tap to manage attendance & GPS',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppSession.isCheckedIn
                                  ? const Color(0xFF065F46)
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppSession.isCheckedIn
                            ? const Color(0xFF059669)
                            : const Color(0xFFD97706),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        AppSession.isCheckedIn ? 'Manage' : 'Check In',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 16, bottom: 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAD9D3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFE05D44), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Color(0xFFE05D44), fontSize: 13),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadDashboard,
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              ),
            _isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : StockValueCard(dashboard: _dashboard),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                QuickActionButton(
                  icon: Icons.inventory_2_rounded,
                  label: "Stock",
                  bgColor: const Color(0xFFFBE8B8),
                  iconColor: const Color(0xFFB8860B),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const StockScreen()),
                  ),
                ),
                QuickActionButton(
                  icon: Icons.shopping_cart_rounded,
                  label: "Net sale",
                  bgColor: const Color(0xFFD6F0E3),
                  iconColor: const Color(0xFF1FAA6D),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NetSalesScreen()),
                  ),
                ),

                QuickActionButton(
                  icon: Icons.receipt_rounded,
                  label: "Installment",
                  bgColor: const Color(0xFFFAD9D3),
                  iconColor: const Color(0xFFE05D44),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InstallmentReportScreen()),
                  ),
                ),
                QuickActionButton(
                  icon: Icons.menu_book_rounded,
                  label: "Cashbook",
                  bgColor: const Color(0xFFFBE8B8),
                  iconColor: const Color(0xFFB8860B),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CashbookScreen()),
                  ),
                ),
                QuickActionButton(
                  icon: Icons.trending_up_rounded,
                  label: "P/L",
                  bgColor: const Color(0xFFE0E4FA),
                  iconColor: const Color(0xFF4A5FD6),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfitLossScreen()), //DailyReportScreen
                  ),
                ),
              ],
            ),
            // const SizedBox(height: 16),
            // _buildSliderDots(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "This month",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    "View report",
                    style: TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MonthlyStatCard(
              icon: Icons.receipt_long_rounded,
              iconBgColor: const Color(0xFFFAD9D3),
              iconColor: const Color(0xFFE05D44),
              amount: formatRupees(_dashboard?.monthlyExpense ?? 0),
              label: "Monthly expense",
            ),
            const SizedBox(height: 12),
            MonthlyStatCard(
              icon: Icons.volunteer_activism_rounded,
              iconBgColor: const Color(0xFFD6F0E3),
              iconColor: const Color(0xFF1FAA6D),
              amount: formatRupees(_dashboard?.monthlyInstallments ?? 0),
              label: "Monthly installments",
            ),
            const SizedBox(height: 12),
            MonthlyStatCard(
              icon: Icons.shopping_bag_rounded,
              iconBgColor: const Color(0xFFFBE8B8),
              iconColor: const Color(0xFFB8860B),
              amount: formatRupees(_dashboard?.totalNetSales ?? 0),
              label: "Net sale - Qty ${_dashboard?.totalNetSalesQty ?? 0}",
            ),
            const SizedBox(height: 24),
            const Text(
              "Shortcuts",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            const ShortcutsGrid(),
            const SizedBox(height: 100),
          ],
        ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }

  Widget _buildSliderDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.chevron_left, color: AppColors.textGrey, size: 18),
        Expanded(
          child: Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        Icon(Icons.chevron_right, color: AppColors.textGrey, size: 18),
      ],
    );
  }
}
