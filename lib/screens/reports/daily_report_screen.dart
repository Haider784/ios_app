import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/theme_provider.dart';
import '../../models/daily_sale_model.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/reports/daily_sale_card.dart';
import '../../widgets/reports/monthly_sale_summary_card.dart';
import '../../widgets/reports/detail_rows_card.dart';

class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = -1; // Daily report isn't one of the 5 main tabs

  final List<DailySaleModel> _sales = [
    DailySaleModel(
      customerName: "Ansar Mehmood",
      initials: "AM",
      dateTime: "26 Jul 2026, 12:00 AM",
      saleType: "Installment",
      productName: "Refrigerator",
      productBrand: "Haire",
      productModel: "HRF 458 IPRA",
      viewCount: 137181,
      total: 115000,
      qty: 1,
      discount: 0,
      productIcon: Icons.kitchen_rounded,
      productIconBg: const Color(0xFFD6F0E3),
      productIconColor: const Color(0xFF1FAA6D),
    ),
    DailySaleModel(
      customerName: "Mazhar Abbas",
      initials: "MA",
      dateTime: "23 Jul 2026, 12:00 AM",
      saleType: "Installment",
      productName: "Mobile",
      productBrand: "Infinix",
      productModel: "NOT 60 P 8/256",
      viewCount: 137165,
      total: 116000,
      qty: 1,
      discount: 0,
      productIcon: Icons.smartphone_rounded,
      productIconBg: const Color(0xFFE0E4FA),
      productIconColor: const Color(0xFF4A5FD6),
    ),
  ];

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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _dateRangeSearchRow(ext),
                    const SizedBox(height: 20),
                    _saleListHeader(ext),
                    const SizedBox(height: 14),
                    ..._sales.map((s) => DailySaleCard(data: s, onTap: () {})),
                    const SizedBox(height: 6),
                    MonthlySaleSummaryCard(
                      today: "Rs. 698,104",
                      monthly: "Rs. 6,035,559",
                      yearly: "Rs. 36,904,864",
                    ),
                    const SizedBox(height: 16),
                    DetailRowsCard(
                      icon: Icons.person_add_alt_1_rounded,
                      iconBg: const Color(0xFFD6F0E3),
                      iconColor: const Color(0xFF1FAA6D),
                      title: "Fresh A/C Detail",
                      rows: [
                        DetailRow(label: "Today", value: "1"),
                        DetailRow(label: "Monthly", value: "321"),
                        DetailRow(
                          label: "Pending",
                          value: "3",
                          valueColor: const Color(0xFFE05D44),
                        ),
                        DetailRow(
                          label: "Total",
                          value: "324",
                          valueColor: const Color(0xFF1FAA6D),
                        ),
                      ],
                    ),
                    DetailRowsCard(
                      icon: Icons.volunteer_activism_rounded,
                      iconBg: const Color(0xFFFAD9D3),
                      iconColor: const Color(0xFFE05D44),
                      title: "Fresh Recovery Detail",
                      rows: [
                        DetailRow(label: "Today", value: "Rs. 4,200"),
                        DetailRow(label: "Monthly", value: "Rs. 2,755,435"),
                        DetailRow(
                          label: "Pending",
                          value: "Rs. 27,600",
                          valueColor: const Color(0xFFE05D44),
                        ),
                        DetailRow(
                          label: "Total",
                          value: "Rs. 3,237,099",
                          valueColor: const Color(0xFF1FAA6D),
                        ),
                      ],
                    ),
                    DetailRowsCard(
                      icon: Icons.badge_rounded,
                      iconBg: const Color(0xFFE0E4FA),
                      iconColor: const Color(0xFF4A5FD6),
                      title: "A/C Detail",
                      rows: [
                        DetailRow(label: "New Open", value: "51"),
                        DetailRow(
                          label: "Live",
                          value: "517",
                          valueColor: const Color(0xFF1FAA6D),
                        ),
                        DetailRow(label: "Closed", value: "1238"),
                        DetailRow(label: "Total", value: "1757"),
                      ],
                    ),
                    DetailRowsCard(
                      icon: Icons.sync_rounded,
                      iconBg: const Color(0xFFE7E0FA),
                      iconColor: const Color(0xFF7A5FD6),
                      title: "Regular A/C Detail",
                      rows: [
                        DetailRow(label: "Today", value: "1"),
                        DetailRow(label: "Monthly", value: "129"),
                        DetailRow(
                          label: "Pending",
                          value: "48",
                          valueColor: const Color(0xFFE05D44),
                        ),
                        DetailRow(label: "Total", value: "177"),
                      ],
                    ),
                    DetailRowsCard(
                      icon: Icons.lock_clock_rounded,
                      iconBg: const Color(0xFFFBE8B8),
                      iconColor: const Color(0xFFB8860B),
                      title: "Regular Recovery Detail",
                      rows: [
                        DetailRow(label: "Today", value: "Rs. 8,500"),
                        DetailRow(
                          label: "Monthly",
                          value: "Rs. 1,191,254",
                          valueColor: const Color(0xFFB8860B),
                        ),
                        DetailRow(
                          label: "Pending",
                          value: "Rs. 1,099,999",
                          valueColor: const Color(0xFFE05D44),
                        ),
                        DetailRow(
                          label: "Total",
                          value: "Rs. 1,384,625",
                          valueColor: const Color(0xFF1FAA6D),
                        ),
                      ],
                    ),
                    const SizedBox(height: 100),
                  ],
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
                  "Daily Report",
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
                        text: "Daily Report",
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

  Widget _dateRangeSearchRow(AppThemeExtension ext) {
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
                  "26 Jul – 29 Jul",
                  style: TextStyle(color: ext.textPrimary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ext.cardBg,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
            ],
          ),
          child: const Icon(Icons.search, color: AppColors.gold, size: 18),
        ),
      ],
    );
  }

  Widget _saleListHeader(AppThemeExtension ext) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Sale List",
          style: TextStyle(
            color: ext.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          "6 entries",
          style: TextStyle(color: ext.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}