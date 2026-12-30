import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../models/stock_list_model.dart';
import '../../models/stock_product_model.dart';
import '../../services/stock_service.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/stock/stock_stat_card.dart';
import '../../widgets/stock/pill_action_button.dart';
import '../../widgets/stock/product_card.dart';
import '../../core/utils/formatters.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  int _currentIndex = 1;

  bool _isLoading = true;
  String? _errorMessage;
  StockListModel? _stockList;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadStock();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStock() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await StockService.fetchStockList();
      if (!mounted) return;
      setState(() {
        _stockList = result;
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

  List<StockProductModel> get _filteredItems {
    final items = _stockList?.items ?? [];
    if (_searchQuery.trim().isEmpty) return items;
    final q = _searchQuery.trim().toLowerCase();
    return items.where((p) {
      return p.productName.toLowerCase().contains(q) ||
          p.modelName.toLowerCase().contains(q) ||
          p.makeName.toLowerCase().contains(q);
    }).toList();
  }

  IconData _iconFor(String key) {
    switch (key) {
      case "fridge":
        return Icons.kitchen_rounded;
      case "washing":
        return Icons.local_laundry_service_rounded;
      case "ac":
        return Icons.ac_unit_rounded;
      case "led":
        return Icons.tv_rounded;
      case "mobile":
        return Icons.smartphone_rounded;
      default:
        return Icons.devices_other_rounded;
    }
  }

  Color _iconBgFor(String key) {
    switch (key) {
      case "fridge":
        return const Color(0xFFFBE8B8);
      case "washing":
        return const Color(0xFFE0E4FA);
      case "ac":
        return const Color(0xFFFAD9D3);
      case "led":
        return const Color(0xFFD8ECE3);
      case "mobile":
        return const Color(0xFFE3E0FA);
      default:
        return Colors.grey.shade200;
    }
  }

  Color _iconColorFor(String key) {
    switch (key) {
      case "fridge":
        return const Color(0xFFB8860B);
      case "washing":
        return const Color(0xFF4A5FD6);
      case "ac":
        return const Color(0xFFE05D44);
      case "led":
        return const Color(0xFF1FAA6D);
      case "mobile":
        return const Color(0xFF6C4AD6);
      default:
        return Colors.grey;
    }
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
                onRefresh: _loadStock,
                color: AppColors.gold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      _searchBar(ext),
                      const SizedBox(height: 16),
                      _statsRow(),
                      // const SizedBox(height: 18),
                      // _actionButtonsRow(),
                      const SizedBox(height: 10),
                      _productsHeader(ext),
                      const SizedBox(height: 10),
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

    if (_errorMessage != null) {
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
              onPressed: _loadStock,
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

    final items = _filteredItems;

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            "No products found.",
            style: TextStyle(color: ext.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return Column(
      children: items.map((item) {
        final product = item.toProductModel();
        return ProductCard(
          product: product,
          icon: _iconFor(product.icon),
          iconBg: _iconBgFor(product.icon),
          iconColor: _iconColorFor(product.icon),
          onTap: () {},
        );
      }).toList(),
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
                  "Stock List",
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
                        text: "Product Stock",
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
            onTap: _loadStock,
          ),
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
                hintText: "Search product, model...",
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
    final list = _stockList;
    final totalItems = list?.totalRecord ?? 0;
    final totalQty = list?.totalQty ?? 0;
    final totalValue = list?.totalAmount ?? 0;

    return Row(
      children: [
        // Expanded(
        //   // child: StockStatCard(
        //   //   label: "TOTAL ITEMS",
        //   //   value: _isLoading ? "--" : "$totalItems",
        //   //   valueColor: AppColors.gold,
        //   // ),
        // ),
        // const SizedBox(width: 10),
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
            label: "STOCK VALUE",
            value: _isLoading ? "--" : formatRupees(totalValue),
            valueColor: const Color(0xFFE05D44),
          ),
        ),
      ],
    );
  }

  Widget _actionButtonsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          PillActionButton(
            icon: Icons.add,
            label: "New Stock",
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
          PillActionButton(
            icon: Icons.check_circle_outline_rounded,
            label: "Sale List",
            bgColor: Colors.transparent,
            contentColor: const Color(0xFF1FAA6D),
            filled: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _productsHeader(AppThemeExtension ext) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "PRODUCTS",
          style: TextStyle(
            color: ext.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.6,
          ),
        ),
        Text(
          _isLoading
              ? "Loading..."
              : "Showing ${_filteredItems.length} of ${_stockList?.totalRecord ?? 0}",
          style: TextStyle(color: ext.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
