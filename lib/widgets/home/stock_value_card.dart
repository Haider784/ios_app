import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/dashboard_model.dart';
import '../../core/utils/formatters.dart';

/// Data for a single slide in the [StockValueCard] slider.
class _SlideData {
  final Color bgColor;
  final Color accentColor;
  final String title;
  final String mainValue;
  final IconData icon;
  final String subLabel1;
  final String subValue1;
  final Color subColor1;
  final String subLabel2;
  final String subValue2;
  final Color subColor2;

  const _SlideData({
    required this.bgColor,
    required this.accentColor,
    required this.title,
    required this.mainValue,
    required this.icon,
    required this.subLabel1,
    required this.subValue1,
    required this.subColor1,
    required this.subLabel2,
    required this.subValue2,
    required this.subColor2,
  });
}

/// Swipeable slider of dashboard summary cards (stock value, stock qty,
/// sales overview, customers overview). Replaces the old single static
/// "Total current stock value" card.
class StockValueCard extends StatefulWidget {
  final DashboardModel? dashboard;

  const StockValueCard({super.key, required this.dashboard});

  @override
  State<StockValueCard> createState() => _StockValueCardState();
}

class _StockValueCardState extends State<StockValueCard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_SlideData> _buildSlides() {
    final d = widget.dashboard;

    return [
      // 1. Total stock value
      _SlideData(
        bgColor: AppColors.navyDark,
        accentColor: AppColors.goldLight,
        title: "Total current stock value",
        mainValue: formatRupees(d?.totalStock ?? 0),
        icon: Icons.inventory_2_rounded,
        subLabel1: "Installment Stock",
        subValue1: formatRupees(d?.totalInstallmentSales ?? 0),
        subColor1: AppColors.goldLight,
        subLabel2: "Advance",
        subValue2: formatRupees(d?.advance ?? 0),
        subColor2: const Color(0xFF5FE0C1),
      ),
      // 2. Stock quantity overview
      _SlideData(
        bgColor: const Color(0xFF0F5C4A),
        accentColor: const Color(0xFF7FE0C4),
        title: "Total stock quantity",
        mainValue: "${formatNumber(d?.totalStockQty ?? 0)} pcs",
        icon: Icons.widgets_rounded,
        subLabel1: "Net Sale Qty",
        subValue1: "${formatNumber(d?.totalNetSalesQty ?? 0)} pcs",
        subColor1: const Color(0xFF7FE0C4),
        subLabel2: "Installment Qty",
        subValue2: formatNumber(d?.totalInstallmentQty ?? 0),
        subColor2: const Color(0xFFF0C674),
      ),
      // 3. Sales & expenses overview
      _SlideData(
        bgColor: const Color(0xFF3B2E5A),
        accentColor: const Color(0xFFC9A6FF),
        title: "Total net sales",
        mainValue: formatRupees(d?.totalNetSales ?? 0),
        icon: Icons.trending_up_rounded,
        subLabel1: "Monthly Expense",
        subValue1: formatRupees(d?.monthlyExpense ?? 0),
        subColor1: const Color(0xFFFAA6A6),
        subLabel2: "Monthly Installments",
        subValue2: formatRupees(d?.monthlyInstallments ?? 0),
        subColor2: const Color(0xFFC9A6FF),
      ),
      // 4. Customers / installments overview
      _SlideData(
        bgColor: const Color(0xFF5A3A2E),
        accentColor: const Color(0xFFF0C674),
        title: "Total installment customers",
        mainValue: formatNumber(d?.installments.totalCustomers ?? 0),
        icon: Icons.people_alt_rounded,
        subLabel1: "Paid Customers",
        subValue1: formatNumber(d?.installments.totalPaidCustomers ?? 0),
        subColor1: const Color(0xFF7FE0C4),
        subLabel2: "Unpaid Customers",
        subValue2: formatNumber(d?.installments.totalUnpaidCustomers ?? 0),
        subColor2: const Color(0xFFE08F7F),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final slides = _buildSlides();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 168,
          child: PageView.builder(
            controller: _pageController,
            itemCount: slides.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(right: index == slides.length - 1 ? 0 : 8),
              child: _buildSlide(slides[index]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            slides.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: _currentPage == index ? 18 : 6,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? AppColors.gold
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlide(_SlideData slide) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: slide.bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: slide.bgColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  slide.title,
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                ),
              ),
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(slide.icon, color: slide.accentColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            slide.mainValue,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _subValue(
                  label: slide.subLabel1,
                  value: slide.subValue1,
                  color: slide.subColor1,
                ),
              ),
              Expanded(
                child: _subValue(
                  label: slide.subLabel2,
                  value: slide.subValue2,
                  color: slide.subColor2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _subValue({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
