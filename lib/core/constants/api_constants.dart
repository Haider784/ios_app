import '../session/app_session.dart';

class ApiConstants {
  /// Central directory domain used to fetch the list of active branches
  /// (and legacy login fallback).
  ///
  /// PRODUCTION LIVE (active):
  static const String authBaseUrl = "https://testpos.haddocksoft.com/api";
  // LOCAL WAMP TESTING (uncomment only for local dev):
  // static const String authBaseUrl = "http://localhost/askari/test_pos/api";

  /// GET endpoint returning all active branches with their `base_url`.
  static const String branches = "$authBaseUrl/branches";

  /// POST endpoint that auto-detects the user's branch across all active branches
  /// using only Email/Username + Password (zero branch dropdown needed).
  static const String autoLogin = "$authBaseUrl/auto-login";

  /// Legacy central POST login endpoint (kept for backwards compatibility).
  static const String login = "$authBaseUrl/login";

  /// Base URL used for all DATA & ATTENDANCE endpoints on the selected branch.
  static String get dataBaseUrl => AppSession.baseUrl ?? authBaseUrl;

  /// Staff login directly against the SELECTED branch's Web POS `user` table
  /// (1 unified user table shared by Web POS and Mobile App).
  static String get staffLogin => "$dataBaseUrl/staff-login";

  /// Revoke current Bearer token on the selected branch.
  static String get staffLogout => "$dataBaseUrl/staff-logout";

  /// Unified Attendance & Single-Row Live Location endpoints on the branch server.
  static String get attendanceStatus => "$dataBaseUrl/attendance/status";
  static String get attendanceHistory => "$dataBaseUrl/attendance/history";
  static String get attendanceCheckIn => "$dataBaseUrl/attendance/check-in";
  static String get attendanceCheckOut => "$dataBaseUrl/attendance/check-out";
  static String get attendanceLiveLocation =>
      "$dataBaseUrl/attendance/live-location";
  static String get attendanceCheckLocationRequest =>
      "$dataBaseUrl/attendance/check-location-request";
  static String get attendanceFcmToken => "$dataBaseUrl/attendance/fcm-token";

  /// Admin-only live location endpoints on the branch server.
  static String get attendanceLiveLocations =>
      "$dataBaseUrl/attendance/live-locations";
  static String get attendanceRequestLiveLocation =>
      "$dataBaseUrl/attendance/request-live-location";

  /// Base URL of the *website* (not the `/api` endpoint) for the
  /// currently logged-in branch — used to open web pages (like the
  /// customer ledger detail) inside an in-app WebView.
  static String get webBaseUrl {
    final base = dataBaseUrl;
    return base.endsWith('/api')
        ? base.substring(0, base.length - '/api'.length)
        : base;
  }

  /// Full URL to a given customer's ledger detail page, opened inside
  /// the app's WebView when an installment customer card is tapped.
  static String customerLedgerUrl(String customerId) =>
      "$webBaseUrl/customer/ledger-by-id/$customerId";

  static String get dashboard => "$dataBaseUrl/dashboard";

  static String get productStockList =>
      "$dataBaseUrl/product-stock-data-list-current";

  static String get netSalesMonthly =>
      "$dataBaseUrl/net-sale-data-list-monthly";

  static String get cashBookDaily => "$dataBaseUrl/cash-book-data-daily";

  static String get customerInstallmentList =>
      "$dataBaseUrl/customer-installment-list-all-data-current";

  static String get profitLossMonthly =>
      "$dataBaseUrl/profit-lose-monthly-data-total";
}
