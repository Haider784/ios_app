import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/formatters.dart';
import '../../providers/theme_provider.dart';
import '../../models/cash_book_model.dart';
import '../../models/invoice_model.dart';
import '../../services/cash_book_service.dart';
import '../../widgets/cashbook/bf_row.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/cashbook/cash_entry_card.dart';
import '../../widgets/cashbook/overall_summary_card.dart';
import '../invoice/invoice_view_screen.dart';

class CashbookScreen extends StatefulWidget {
  const CashbookScreen({super.key});

  @override
  State<CashbookScreen> createState() => _CashbookScreenState();
}

class _CashbookScreenState extends State<CashbookScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = -1; // Cashbook isn't one of the 5 main tabs

  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  CashBookModel? _cashBook;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Date range filter — defaults to "today" so behaviour is unchanged
  // until the user actually picks a different range.
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();

  String _formatForApi(DateTime d) =>
      "${d.year.toString().padLeft(4, '0')}-"
      "${d.month.toString().padLeft(2, '0')}-"
      "${d.day.toString().padLeft(2, '0')}";

  @override
  void initState() {
    super.initState();
    _loadCashBook();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCashBook() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await CashBookService.fetchCashBook(
        startDate: _formatForApi(_startDate),
        endDate: _formatForApi(_endDate),
      );
      if (!mounted) return;
      setState(() {
        _cashBook = result;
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
      final result = await CashBookService.fetchCashBook(
        startDate: _formatForApi(_startDate),
        endDate: _formatForApi(_endDate),
      );
      if (!mounted) return;
      setState(() {
        _cashBook = result;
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

  List<CashBookTransactionModel> get _filteredTransactions {
    final list = _cashBook?.transactions ?? [];
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.trim().toLowerCase();
    return list.where((t) {
      return t.parentName.toLowerCase().contains(q) ||
          t.transactionTypeName.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.slipNumber.toLowerCase().contains(q);
    }).toList();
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
                onRefresh: _loadCashBook,
                color: AppColors.gold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      // _searchBar(ext),
                      // const SizedBox(height: 14),
                      _dateRangeBar(ext),
                      const SizedBox(height: 16),
                      // _actionButtonsRow(ext),
                      // const SizedBox(height: 20),
                      _entriesHeader(ext),
                      const SizedBox(height: 14),
                      _buildBody(ext),
                      const SizedBox(height: 20),
                      if (_cashBook != null) OverallSummaryCard(cashBook: _cashBook!),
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

  /// Loading / error / empty / loaded states for the B/F row + transaction
  /// list + totals footer.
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
            Icon(Icons.error_outline_rounded, color: ext.textSecondary, size: 36),
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: ext.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _loadCashBook,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Retry",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final cashBook = _cashBook;
    if (cashBook == null) return const SizedBox.shrink();

    final entries = _filteredTransactions;

    return Column(
      children: [
        BfRow(amount: cashBook.bf, isCredit: cashBook.bf >= 0),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Text(
              "No transactions found.",
              style: TextStyle(color: ext.textSecondary, fontSize: 13),
            ),
          )
        else
          ...entries.map(
            (t) => CashEntryCard(
              entry: cashEntryFromTransaction(t),
              onTap: () {},
              onViewInvoice: () => _openInvoice(t),
            ),
          ),
        const SizedBox(height: 6),
        _totalsFooter(ext, cashBook),
      ],
    );
  }

  void _openInvoice(CashBookTransactionModel transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceViewScreen(
          invoice: InvoiceModel.fromCashEntry(transaction),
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
                  "Cash Book",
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
                        text: "Cash Book",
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
        child: isBusy
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.gold,
                ),
              )
            : Icon(icon, color: AppColors.gold, size: 18),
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
                      hintText: "Search name, receipt no...",
                      hintStyle: TextStyle(color: ext.textSecondary, fontSize: 13),
                      border: InputBorder.none,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.print_outlined, color: Colors.white, size: 20),
        ),
      ],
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
    _loadCashBook();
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

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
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
                  const Icon(Icons.calendar_today_rounded,
                      size: 15, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(color: ext.textPrimary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _pickDateRange,
          child: Container(
            padding: const EdgeInsets.all(12),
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
            child: const Icon(Icons.tune_rounded, color: AppColors.gold, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _actionButtonsRow(AppThemeExtension ext) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 16, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  "Expense",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        GestureDetector(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: ext.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.filter_alt_outlined, size: 16, color: ext.textSecondary),
                const SizedBox(width: 6),
                Text(
                  "Select Type",
                  style: TextStyle(
                      color: ext.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _entriesHeader(AppThemeExtension ext) {
    final count = _cashBook?.transactions.length ?? 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "RECENT ENTRIES",
          style: TextStyle(
            color: ext.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.6,
          ),
        ),
        Text(
          count > 0 ? "$count entries" : "",
          style: TextStyle(color: ext.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _totalsFooter(AppThemeExtension ext, CashBookModel cashBook) {
    final closing = cashBook.closingBalance;
    final isPositive = closing >= 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total In",
                style: TextStyle(color: ext.textSecondary, fontSize: 12),
              ),
              Text(
                formatRupees(cashBook.totalIn),
                style: const TextStyle(
                  color: Color(0xFF1FAA6D),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Out",
                style: TextStyle(color: ext.textSecondary, fontSize: 12),
              ),
              Text(
                formatRupees(cashBook.totalOut),
                style: const TextStyle(
                  color: Color(0xFFE05D44),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Divider(height: 22, color: Colors.grey.withOpacity(0.15)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Closing Balance",
                style: TextStyle(
                  color: ext.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                formatRupees(closing),
                style: TextStyle(
                  color: isPositive
                      ? const Color(0xFF1FAA6D)
                      : const Color(0xFFE05D44),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
