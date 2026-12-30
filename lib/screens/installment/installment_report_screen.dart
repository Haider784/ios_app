import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/theme_provider.dart';
import '../../models/installment_list_model.dart';
import '../../models/installment_customer_model.dart';
import '../../models/installment_totals_model.dart';
import '../../services/installment_service.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/installment/installment_customer_card.dart';
import 'customer_ledger_screen.dart';
import '../../widgets/installment/filter_pill.dart';
import '../../widgets/installment/pagination_bar.dart';
import '../../widgets/installment/grand_totals_card.dart';

enum _TypeFilter { all, fresh, regular }

class InstallmentReportScreen extends StatefulWidget {
  const InstallmentReportScreen({super.key});

  @override
  State<InstallmentReportScreen> createState() => _InstallmentReportScreenState();
}

class _InstallmentReportScreenState extends State<InstallmentReportScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 3;

  bool _isLoading = true;
  String? _errorMessage;
  InstallmentListModel? _installmentList;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  _TypeFilter _typeFilter = _TypeFilter.all;

  int _currentPage = 1;
  static const int _pageSize = 50;

  @override
  void initState() {
    super.initState();
    _loadInstallments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInstallments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await InstallmentService.fetchInstallmentList();
      if (!mounted) return;
      setState(() {
        _installmentList = result;
        _isLoading = false;
        _currentPage = 1;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  List<InstallmentCustomerModel> get _filteredCustomers {
    final items = _installmentList?.customers ?? [];
    Iterable<InstallmentCustomerModel> result = items;

    if (_typeFilter == _TypeFilter.fresh) {
      result = result.where((c) => c.isFresh);
    } else if (_typeFilter == _TypeFilter.regular) {
      result = result.where((c) => !c.isFresh);
    }

    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((c) =>
          c.customerName.toLowerCase().contains(q) ||
          c.accountNumber.toLowerCase().contains(q) ||
          c.childAccountNumber.toLowerCase().contains(q) ||
          c.customerCnic.toLowerCase().contains(q) ||
          c.customerPhone.toLowerCase().contains(q));
    }

    return result.toList();
  }

  int get _totalPages {
    final count = _filteredCustomers.length;
    if (count == 0) return 1;
    return (count / _pageSize).ceil();
  }

  List<InstallmentCustomerModel> get _pagedCustomers {
    final filtered = _filteredCustomers;
    final start = (_currentPage - 1) * _pageSize;
    if (start >= filtered.length) return [];
    final end = (start + _pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _currentPage = 1;
    });
  }

  void _onTypeFilterChanged(_TypeFilter filter) {
    setState(() {
      _typeFilter = filter;
      _currentPage = 1;
    });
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
                onRefresh: _loadInstallments,
                color: AppColors.gold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _searchBar(ext),
                      const SizedBox(height: 14),
                      // _filterRow(ext),
                      // const SizedBox(height: 20),
                      _customersHeader(ext),
                      const SizedBox(height: 14),
                      _buildBody(ext),
                      const SizedBox(height: 10),
                      if (!_isLoading && _errorMessage == null) _paginationFooter(ext),
                      const SizedBox(height: 20),
                      if (!_isLoading && _errorMessage == null)
                        GrandTotalsCard(
                          totals: _installmentList?.totals ?? InstallmentTotalsModel.empty(),
                        ),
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
              onPressed: _loadInstallments,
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

    final items = _pagedCustomers;

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            "No customers found.",
            style: TextStyle(color: ext.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    return Column(
      children: items
          .map((c) => InstallmentCustomerCard(
                data: c,
                onTap: () => _openLedger(c),
              ))
          .toList(),
    );
  }

  /// Opens the tapped customer's ledger detail page (a page hosted on
  /// the branch's own website) inside an in-app WebView.
  void _openLedger(InstallmentCustomerModel customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerLedgerScreen(
          customerId: customer.customerId,
          customerName: customer.customerName,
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
                  "Installment Report",
                  style: TextStyle(
                    color: ext.textPrimary,
                    fontSize: 19,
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
                        text: "Installment Report",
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
            onTap: _loadInstallments,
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
    return Row(
      children: [
        Expanded(
          child: Container(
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
                      hintText: "Search name, A/C, phone, CNIC...",
                      hintStyle: TextStyle(color: ext.textSecondary, fontSize: 13),
                      border: InputBorder.none,
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterRow(AppThemeExtension ext) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterPill(
            icon: Icons.style_outlined,
            label: _typeFilter == _TypeFilter.all
                ? "Type"
                : (_typeFilter == _TypeFilter.fresh ? "Fresh" : "Regular"),
            onTap: () => _showTypeFilterSheet(ext),
          ),
        ],
      ),
    );
  }

  void _showTypeFilterSheet(AppThemeExtension ext) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ext.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(
                "Filter by Type",
                style: TextStyle(
                  color: ext.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              _typeOption(ext, "All", _TypeFilter.all),
              _typeOption(ext, "Fresh", _TypeFilter.fresh),
              _typeOption(ext, "Regular", _TypeFilter.regular),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _typeOption(AppThemeExtension ext, String label, _TypeFilter value) {
    final isSelected = _typeFilter == value;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.gold : ext.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.gold) : null,
      onTap: () {
        Navigator.pop(context);
        _onTypeFilterChanged(value);
      },
    );
  }

  Widget _customersHeader(AppThemeExtension ext) {
    final total = _filteredCustomers.length;
    final start = total == 0 ? 0 : (_currentPage - 1) * _pageSize + 1;
    final end = ((_currentPage - 1) * _pageSize + _pageSize).clamp(0, total);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "CUSTOMERS",
          style: TextStyle(
            color: ext.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.6,
          ),
        ),
        Text(
          _isLoading ? "Loading..." : "$start–$end of $total",
          style: TextStyle(color: ext.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _paginationFooter(AppThemeExtension ext) {
    final total = _filteredCustomers.length;
    final start = total == 0 ? 0 : (_currentPage - 1) * _pageSize + 1;
    final end = ((_currentPage - 1) * _pageSize + _pageSize).clamp(0, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Showing $start–$end of $total",
          style: TextStyle(color: ext.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 10),
        PaginationBar(
          currentPage: _currentPage,
          totalPages: _totalPages,
          onPageChange: (p) => setState(() => _currentPage = p),
        ),
      ],
    );
  }
}
