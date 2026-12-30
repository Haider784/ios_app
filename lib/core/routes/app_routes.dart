import 'package:flutter/material.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/stock/stock_screen.dart';
import '../../screens/sales/net_sales_screen.dart';
import '../../screens/cashbook/cashbook_screen.dart';
import '../../screens/installment/installment_report_screen.dart';
import '../../screens/reports/profit_loss_screen.dart';
import '../../screens/reports/daily_report_screen.dart';
import '../../screens/attendance/attendance_screen.dart';
// import '../../screens/profile/profile_screen.dart';

class AppRoutes {
  /// Bottom nav tab order: 0 Home, 1 Stock, 2 Net Sale, 3 Installment,
  /// 4 Profit & Loss. Indices 10+ are used for screens reached from the
  /// drawer that aren't one of the 5 main tabs (so they don't collide
  /// with / falsely highlight a bottom tab).
  static void handleNavTap(BuildContext context, int index) {
    Widget? targetScreen;

    switch (index) {
      case 0:
        targetScreen = const HomeScreen();
        break;
      case 1:
        targetScreen = const StockScreen();
        break;
      case 2:
        targetScreen = const NetSalesScreen();
        break;
      case 3:
        targetScreen = const InstallmentReportScreen();
        break;
      case 4:
        targetScreen = const ProfitLossScreen();
        break;
      case 10:
        targetScreen = const CashbookScreen();
        break;
      case 11:
        targetScreen = const DailyReportScreen();
        break;
      case 12:
        targetScreen = const AttendanceScreen();
        break;
    }

    if (targetScreen != null) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => targetScreen!,
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 250),
        ),
      );
    }
  }

}