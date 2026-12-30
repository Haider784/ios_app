import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/customer_portal_service.dart';
import '../auth/qr_scan_screen.dart';
import '../auth/login_screen.dart';

/// Opens a customer's ledger/detail page (a page that lives on the
/// branch's own website, e.g.
/// `https://skp.sultan-electronics.com/customer/ledger-by-id/<customerId>`)
/// inside an in-app WebView, so we don't have to rebuild that whole detail
/// screen natively.
///
/// This screen is shared by two different scenarios:
///
/// 1. **Staff flow** — a logged-in staff member taps a customer card on
///    the installment report. Pass [customerId]; the URL is built using
///    the currently logged-in branch's own base URL via
///    `ApiConstants.customerLedgerUrl`. Normal back button, [isPortalMode]
///    stays false.
/// 2. **Customer portal flow** — an end customer scanned/uploaded their
///    own QR (see [QrScanScreen]). Pass the full [url] straight from the
///    QR instead (it already points at the right branch domain) and set
///    [isPortalMode] to true — there's no "back" to a staff session, so
///    the app bar instead offers a "Scan New QR" option.
class CustomerLedgerScreen extends StatefulWidget {
  final String? customerId;
  final String? url;
  final String? customerName;
  final bool isPortalMode;

  const CustomerLedgerScreen({
    super.key,
    this.customerId,
    this.url,
    this.customerName,
    this.isPortalMode = false,
  }) : assert(
          customerId != null || url != null,
          'Either customerId (staff flow) or url (customer portal flow) must be provided.',
        );

  @override
  State<CustomerLedgerScreen> createState() => _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends State<CustomerLedgerScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    final url = widget.url ?? ApiConstants.customerLedgerUrl(widget.customerId!);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _errorMessage = "Page load nahi ho saki (${error.description}).";
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }

  Future<void> _scanNewQr() async {
    await CustomerPortalService.clearLedgerLink();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const QrScanScreen()),
    );
  }

  /// Clears the saved customer-portal link and returns to the staff
  /// Login screen — mainly useful while testing on the same device, or
  /// if a staff member needs to log in on a phone that's already
  /// remembering a customer's ledger link.
  Future<void> _goToStaffLogin() async {
    await CustomerPortalService.clearLedgerLink();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: ext.cardBg,
        elevation: 0,
        automaticallyImplyLeading: !widget.isPortalMode,
        iconTheme: IconThemeData(color: ext.textPrimary),
        title: Text(
          widget.customerName?.trim().isNotEmpty == true
              ? widget.customerName!
              : "Customer Ledger",
          style: TextStyle(
            color: ext.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppColors.gold),
            onPressed: () => _controller.reload(),
          ),
          if (widget.isPortalMode)
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: ext.textPrimary),
              onSelected: (value) {
                if (value == 'scan_new') _scanNewQr();
                if (value == 'staff_login') _goToStaffLogin();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'scan_new',
                  child: Text("Scan New QR"),
                ),
                PopupMenuItem(
                  value: 'staff_login',
                  child: Text("Staff Login"),
                ),
              ],
            ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
          if (_errorMessage != null)
            Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_off_rounded, color: ext.textSecondary, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ext.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _errorMessage = null);
                      _controller.reload();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                    ),
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
