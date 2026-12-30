import 'package:shared_preferences/shared_preferences.dart';

/// Handles the *separate, customer-facing* flow: a branch's customer
/// scans (or uploads) the QR code printed on their invoice/receipt,
/// which encodes a direct link to their own ledger page, e.g.
///   https://skp.sultan-electronics.com/customer/ledger/<token>
///
/// This has nothing to do with staff login (`AuthService` / `AppSession`)
/// — a customer never logs in, they just scan once and the link is
/// remembered on their own phone from then on (see [SplashScreen]),
/// so every time they open the app it goes straight to their ledger.
class CustomerPortalService {
  static const _kLedgerUrlKey = 'customer_portal_ledger_url';
  static const _kLedgerNameKey = 'customer_portal_ledger_name';

  /// Saves the scanned ledger URL (and optionally a display name, if we
  /// ever parse one out of the page/QR) so the app can jump straight
  /// back to it next time, without scanning again.
  static Future<void> saveLedgerLink(String url, {String? customerName}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLedgerUrlKey, url.trim());
    if (customerName != null && customerName.trim().isNotEmpty) {
      await prefs.setString(_kLedgerNameKey, customerName.trim());
    }
  }

  /// Returns the previously saved ledger URL, or null if this customer
  /// hasn't scanned their QR yet on this device.
  static Future<String?> getSavedLedgerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_kLedgerUrlKey);
    return (url == null || url.trim().isEmpty) ? null : url;
  }

  static Future<String?> getSavedCustomerName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLedgerNameKey);
  }

  /// Forgets the saved link — used by the "Scan New QR" option, e.g. if
  /// a different customer wants to use the same phone, or the customer
  /// got a new QR after their plan changed.
  static Future<void> clearLedgerLink() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLedgerUrlKey);
    await prefs.remove(_kLedgerNameKey);
  }

  /// Basic sanity check on whatever the QR decodes to — it just needs
  /// to be a proper http/https link. We deliberately don't hard-code a
  /// single domain or exact path shape here since every branch has its
  /// own subdomain (e.g. skp.sultan-electronics.com).
  static bool isValidLedgerUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null) return false;
    return uri.isScheme('HTTP') || uri.isScheme('HTTPS');
  }
}
