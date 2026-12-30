import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/formatters.dart';
import '../../providers/theme_provider.dart';
import '../../models/profit_loss_model.dart';
import '../../services/profit_loss_service.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/reports/pnl_hero_card.dart';
import '../../widgets/reports/info_stat_card.dart';

class ProfitLossScreen extends StatefulWidget {
  const ProfitLossScreen({super.key});

  @override
  State<ProfitLossScreen> createState() => _ProfitLossScreenState();
}

class _ProfitLossScreenState extends State<ProfitLossScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 4;

  bool _isLoading = true;
  String? _errorMessage;
  ProfitLossModel? _pnl;

  @override
  void initState() {
    super.initState();
    _loadProfitLoss();
  }

  Future<void> _loadProfitLoss() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ProfitLossService.fetchProfitLoss();
      if (!mounted) return;
      setState(() {
        _pnl = result;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("ProfitLossScreen: failed to load P&L data -> $e");
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(ext),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadProfitLoss,
                color: AppColors.gold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _dateAndRefreshRow(ext),
                      const SizedBox(height: 16),
                      _buildBody(ext),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          if (i == _currentIndex) return;
          AppRoutes.handleNavTap(context, i);
        },
      ),
    );
  }

  Widget _buildBody(AppThemeExtension ext) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.gold),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.wifi_off_rounded, color: ext.textSecondary, size: 40),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: ext.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: _loadProfitLoss,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.white,
              ),
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    final pnl = _pnl;
    if (pnl == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: Text(
            "No data available.",
            style: TextStyle(color: ext.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PnlHeroCard(
          amount: formatRupees(pnl.profitLoss),
          actualAmount: formatRupees(pnl.actualAmount),
          netBalance: formatRupees(pnl.totalCashbook),
        ),
        const SizedBox(height: 24),

        _sectionTitle(ext, "Balances & Assets"),
        const SizedBox(height: 12),
        _grid([
          InfoStatCard(
            icon: Icons.inventory_2_rounded,
            iconBg: const Color(0xFFFBE8B8),
            iconColor: const Color(0xFFB8860B),
            label: "Current stock (price)",
            value: formatRupees(pnl.totalStock),
            valueColor: const Color(0xFFB8860B),
          ),
          InfoStatCard(
            icon: Icons.account_balance_rounded,
            iconBg: const Color(0xFFD6F0E3),
            iconColor: const Color(0xFF1FAA6D),
            label: "Total assets",
            value: formatRupees(pnl.totalAssets),
            valueColor: const Color(0xFF1FAA6D),
          ),
          InfoStatCard(
            icon: Icons.description_rounded,
            iconBg: const Color(0xFFE0E4FA),
            iconColor: const Color(0xFF4A5FD6),
            label: "Total bank",
            value: formatRupees(pnl.totalBank),
          ),
          InfoStatCard(
            icon: Icons.attach_money_rounded,
            iconBg: const Color(0xFFFAD9D3),
            iconColor: const Color(0xFFE05D44),
            label: "Total loan",
            value: formatRupees(pnl.totalLoan),
          ),
          InfoStatCard(
            icon: Icons.calendar_month_rounded,
            iconBg: const Color(0xFFFBE8B8),
            iconColor: const Color(0xFFB8860B),
            label: "Last month balance",
            value: formatRupees(pnl.lastMonthClosingBalance),
            valueColor: const Color(0xFFB8860B),
          ),
          InfoStatCard(
            icon: Icons.savings_rounded,
            iconBg: const Color(0xFFD6F0E3),
            iconColor: const Color(0xFF1FAA6D),
            label: "Total deposit",
            value: formatRupees(pnl.totalDeposit),
            valueColor: const Color(0xFF1FAA6D),
          ),
        ]),

        const SizedBox(height: 24),
        _sectionTitle(ext, "Receivables & Payables"),
        const SizedBox(height: 12),
        _grid([
          InfoStatCard(
            icon: Icons.person_rounded,
            iconBg: const Color(0xFFFAD9D3),
            iconColor: const Color(0xFFE05D44),
            label: "Customer remaining",
            value: formatRupees(pnl.customerGrandTotalRemaining.totalRemaining),
            valueColor: const Color(0xFFE05D44),
          ),
          InfoStatCard(
            icon: Icons.local_shipping_rounded,
            iconBg: const Color(0xFFFAD9D3),
            iconColor: const Color(0xFFE05D44),
            label: "Total unpaid supplier",
            value: formatRupees(pnl.totalUnpaidSupplier),
            valueColor: const Color(0xFFE05D44),
          ),
          InfoStatCard(
            icon: Icons.access_time_rounded,
            iconBg: const Color(0xFFFBE8B8),
            iconColor: const Color(0xFFB8860B),
            label: "Grand total pending",
            value: formatRupees(pnl.customerGrandTotalPending),
            valueColor: const Color(0xFFB8860B),
          ),
          InfoStatCard(
            icon: Icons.credit_card_rounded,
            iconBg: const Color(0xFFE0E4FA),
            iconColor: const Color(0xFF4A5FD6),
            label: "Total dealer debit",
            value: formatRupees(pnl.totalDealerDebit),
          ),
        ]),
        const SizedBox(height: 14),
        InfoStatCard(
          icon: Icons.savings_rounded,
          iconBg: const Color(0xFFE0E4FA),
          iconColor: const Color(0xFF4A5FD6),
          label: "Actual amount",
          value: formatRupees(pnl.actualAmount),
          valueColor: const Color(0xFF4A5FD6),
          highlighted: true,
        ),

        const SizedBox(height: 24),
        _sectionTitle(ext, "Sales & Collections"),
        const SizedBox(height: 12),
        _grid([
          InfoStatCard(
            icon: Icons.person_add_alt_1_rounded,
            iconBg: const Color(0xFFD6F0E3),
            iconColor: const Color(0xFF1FAA6D),
            label: "Accounts created",
            value: formatNumber(pnl.totalAccountsCreate),
            valueColor: const Color(0xFF1FAA6D),
          ),
          InfoStatCard(
            icon: Icons.event_available_rounded,
            iconBg: const Color(0xFFFBE8B8),
            iconColor: const Color(0xFFB8860B),
            label: "Items qty (installment)",
            value: "Qty. ${formatNumber(pnl.totalItemsQtyInstallment)}",
            valueColor: const Color(0xFFB8860B),
          ),
          InfoStatCard(
            icon: Icons.receipt_rounded,
            iconBg: const Color(0xFFFBE8B8),
            iconColor: const Color(0xFFB8860B),
            label: "Items price (installment)",
            value: formatRupees(pnl.totalItemsPriceInstallment),
            valueColor: const Color(0xFFB8860B),
          ),
          InfoStatCard(
            icon: Icons.shopping_cart_rounded,
            iconBg: const Color(0xFFE0E4FA),
            iconColor: const Color(0xFF4A5FD6),
            label: "Items qty (net sale)",
            value: "Qty. ${formatNumber(pnl.totalItemsQtyNetsale)}",
          ),
          InfoStatCard(
            icon: Icons.sell_rounded,
            iconBg: const Color(0xFFE0E4FA),
            iconColor: const Color(0xFF4A5FD6),
            label: "Items price (net sale)",
            value: formatRupees(pnl.totalNetSale),
          ),
          InfoStatCard(
            icon: Icons.volunteer_activism_rounded,
            iconBg: const Color(0xFFD6F0E3),
            iconColor: const Color(0xFF1FAA6D),
            label: "Collection amount",
            value: formatRupees(pnl.totalCollectionAmount),
            valueColor: const Color(0xFF1FAA6D),
          ),
          InfoStatCard(
            icon: Icons.calendar_month_rounded,
            iconBg: const Color(0xFFFBE8B8),
            iconColor: const Color(0xFFB8860B),
            label: "Advance amount",
            value: formatRupees(pnl.totalAdvanceAmount),
            valueColor: const Color(0xFFB8860B),
          ),
        ]),

        const SizedBox(height: 24),
        _sectionTitle(ext, "Refunds"),
        const SizedBox(height: 12),
        _grid([
          InfoStatCard(
            icon: Icons.replay_rounded,
            iconBg: const Color(0xFFFAD9D3),
            iconColor: const Color(0xFFE05D44),
            label: "Refund qty",
            value: "Qty. ${formatNumber(pnl.totalRefundQty)}",
          ),
          InfoStatCard(
            icon: Icons.money_off_rounded,
            iconBg: const Color(0xFFFAD9D3),
            iconColor: const Color(0xFFE05D44),
            label: "Refund price",
            value: formatRupees(pnl.totalRefundPrice),
          ),
        ]),
      ],
    );
  }

  Widget _buildHeader(AppThemeExtension ext) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.arrow_back, color: ext.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Profit & Loss",
                  style: TextStyle(
                    color: ext.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "Home / ",
                        style: TextStyle(color: ext.textSecondary, fontSize: 12),
                      ),
                      const TextSpan(
                        text: "P&L Summary",
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _circleIconButton(
            icon: ThemeProvider.isDark
                ? Icons.dark_mode_rounded
                : Icons.light_mode_rounded,
            ext: ext,
            onTap: () {
              ThemeProvider.toggleTheme();
              setState(() {});
            },
          ),
          const SizedBox(width: 8),
          _circleIconButton(icon: Icons.print_outlined, ext: ext, onTap: () {}),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required AppThemeExtension ext,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: ext.cardBg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.gold, size: 18),
      ),
    );
  }

  Widget _dateAndRefreshRow(AppThemeExtension ext) {
    final now = DateTime.now();
    final months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    final dateLabel =
        "${now.year}-${months[now.month - 1]}-${now.day.toString().padLeft(2, '0')}";

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: ext.cardBg,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 15, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  "Date:  $dateLabel",
                  style: TextStyle(color: ext.textPrimary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: _loadProfitLoss,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: ext.cardBg,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.refresh_rounded, size: 15, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Text(
                    _isLoading ? "Loading..." : "Refresh",
                    style: TextStyle(color: ext.textPrimary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(AppThemeExtension ext, String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: ext.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _grid(List<Widget> children) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: children,
    );
  }
}
