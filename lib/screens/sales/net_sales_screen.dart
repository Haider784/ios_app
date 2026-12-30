import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../models/net_sale_list_model.dart';
import '../../models/invoice_model.dart';
import '../../services/net_sales_service.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/stock/pill_action_button.dart';
import '../../widgets/sales/sale_slip_card.dart';
import '../../widgets/stock/stock_stat_card.dart';
import '../../core/utils/formatters.dart';
import '../invoice/invoice_view_screen.dart';

class NetSalesScreen extends StatefulWidget {
  const NetSalesScreen({super.key});

  @override
  State<NetSalesScreen> createState() => _NetSalesScreenState();
}

class _NetSalesScreenState extends State<NetSalesScreen> {
  int _currentIndex = 2;

  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  NetSaleListModel? _netSales;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Date range filter — defaults to "last 30 days" to match the backend's
  // own default, so the screen shows the same range on first load.
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  String _formatForApi(DateTime d) =>
      "${d.year.toString().padLeft(4, '0')}-"
      "${d.month.toString().padLeft(2, '0')}-"
      "${d.day.toString().padLeft(2, '0')}";

  @override
  void initState() {
    super.initState();
    _loadNetSales();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNetSales() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await NetSalesService.fetchNetSales(
        startDate: _formatForApi(_startDate),
        endDate: _formatForApi(_endDate),
      );
      if (!mounted) return;
      setState(() {
        _netSales = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  /// Used by the header refresh icon so it can show a spinner without
  /// swapping out the whole body (unlike pull-to-refresh / initial load).
  Future<void> _onRefreshTap() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      final result = await NetSalesService.fetchNetSales(
        startDate: _formatForApi(_startDate),
        endDate: _formatForApi(_endDate),
      );
      if (!mounted) return;
      setState(() {
        _netSales = result;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  List<SaleSlipModel> get _filteredSlips {
    final slips = _netSales?.slips ?? [];
    if (_searchQuery.trim().isEmpty) return slips;
    final q = _searchQuery.trim().toLowerCase();
    return slips.where((s) {
      final matchesSlip = s.customerName.toLowerCase().contains(q) ||
          s.slipNo.toLowerCase().contains(q);
      final matchesProduct =
          s.products.any((p) => p.productName.toLowerCase().contains(q));
      return matchesSlip || matchesProduct;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(ext),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadNetSales,
                color: AppColors.gold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      _searchBar(ext),
                      const SizedBox(height: 10),
                      _dateRangeBar(ext),
                      const SizedBox(height: 10),
                      _statsRow(),
                      // const SizedBox(height: 16),
                      // _actionButtonsRow(),
                      const SizedBox(height: 15),
                      _transactionsHeader(ext),
                      const SizedBox(height: 14),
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
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.gold),
        ),
      );
    }

    if (_errorMessage != null && _netSales == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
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
              onPressed: _loadNetSales,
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

    final slips = _filteredSlips;

    if (slips.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            "No sales found.",
            style: TextStyle(color: ext.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return Column(
      children: slips
          .map((s) => SaleSlipCard(
                slip: s,
                onViewInvoice: () => _openInvoice(s),
              ))
          .toList(),
    );
  }

  void _openInvoice(SaleSlipModel slip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceViewScreen(
          invoice: InvoiceModel.fromSaleSlip(slip),
        ),
      ),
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
                  "Net Sales",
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
                        text: "Net Sales",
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
          _circleIconButton(
            icon: Icons.refresh_rounded,
            ext: ext,
            onTap: _onRefreshTap,
            isBusy: _isRefreshing,
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required AppThemeExtension ext,
    required VoidCallback onTap,
    bool isBusy = false,
  }) {
    return GestureDetector(
      onTap: isBusy ? null : onTap,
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
        child: isBusy
            ? const Padding(
                padding: EdgeInsets.all(11),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.gold,
                ),
              )
            : Icon(icon, color: AppColors.gold, size: 18),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.gold,
              ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;

    setState(() {
      _startDate = picked.start;
      _endDate = picked.end;
    });
    _loadNetSales();
  }

  Widget _dateRangeBar(AppThemeExtension ext) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    String fmt(DateTime d) =>
        "${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}";
    final label = fmt(_startDate) == fmt(_endDate)
        ? fmt(_startDate)
        : "${fmt(_startDate)} — ${fmt(_endDate)}";

    return GestureDetector(
      onTap: _pickDateRange,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: ext.cardBg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, size: 15, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: ext.textPrimary, fontSize: 13),
              ),
            ),
            Icon(Icons.tune_rounded, color: AppColors.gold, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _searchBar(AppThemeExtension ext) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: ext.textSecondary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: ext.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: "Search customer, invoice...",
                hintStyle: TextStyle(color: ext.textSecondary, fontSize: 13),
                border: InputBorder.none,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tune_rounded, color: AppColors.gold, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _statsRow() {
    final totalQty = _netSales?.totalQty ?? 0;
    final totalAmount = _netSales?.totalAmount ?? 0;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: StockStatCard(
            label: "TOTAL QTY",
            value: _isLoading ? "--" : formatNumber(totalQty),
            valueColor: const Color(0xFF1FAA6D),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: StockStatCard(
            label: "NET SALE",
            value: _isLoading ? "--" : formatRupees(totalAmount),
            valueColor: const Color(0xFFE05D44),
          ),
        ),
      ],
    );
  }

  Widget _actionButtonsRow() {
    return Row(
      children: [
        PillActionButton(
          icon: Icons.add,
          label: "New Sale",
          bgColor: AppColors.gold,
          contentColor: Colors.white,
          onTap: () {},
        ),
        PillActionButton(
          icon: Icons.replay_rounded,
          label: "Refund List",
          bgColor: Colors.transparent,
          contentColor: Colors.grey,
          filled: false,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _transactionsHeader(AppThemeExtension ext) {
    final total = _filteredSlips.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "TRANSACTIONS",
          style: TextStyle(
            color: ext.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.6,
          ),
        ),
        Text(
          _isLoading ? "Loading..." : "$total sale${total == 1 ? '' : 's'}",
          style: TextStyle(color: ext.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
