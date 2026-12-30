import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/invoice_model.dart';
import '../../services/invoice_pdf_service.dart';

/// Shows a single invoice/receipt (from a net-sale slip or a cashbook
/// entry) with the same "bank slip" style layout, plus Download and
/// Share actions that export the same data as a PDF.
class InvoiceViewScreen extends StatefulWidget {
  final InvoiceModel invoice;

  /// Shop/branch name shown on the invoice. Defaults to the branch the
  /// user is currently logged into (from [AppSession], set at
  /// login/branch-select) instead of a hardcoded shop name — each
  /// branch's staff will always see their own branch name here.
  final String? shopName;

  const InvoiceViewScreen({
    super.key,
    required this.invoice,
    this.shopName,
  });

  @override
  State<InvoiceViewScreen> createState() => _InvoiceViewScreenState();
}

class _InvoiceViewScreenState extends State<InvoiceViewScreen> {
  bool _isDownloading = false;
  bool _isSharing = false;

  /// The branch/shop name to print on the invoice: whatever was passed
  /// in explicitly, else the branch the user is currently logged into.
  String get _shopName =>
      widget.shopName ?? AppSession.branchName ?? "Sultan Electronics";

  Future<void> _handleDownload() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      final saved = await InvoicePdfService.download(
        widget.invoice,
        shopName: _shopName,
      );
      if (!mounted || !saved) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invoice saved")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not save invoice: $e")),
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _handleShare() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      await InvoicePdfService.share(widget.invoice, shopName: _shopName);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not share invoice: $e")),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final invoice = widget.invoice;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(ext),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  children: [
                    _receiptCard(ext, invoice),
                    const SizedBox(height: 20),
                    _actionButtonsRow(),
                  ],
                ),
              ),
            ),
          ],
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
            child: Text(
              "Invoice",
              style: TextStyle(
                color: ext.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptCard(AppThemeExtension ext, InvoiceModel invoice) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: invoice.amountColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 14),
          Text(
            invoice.statusTitle,
            style: TextStyle(
              color: invoice.amountColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 20),
          _amountBanner(ext, invoice),
          const SizedBox(height: 14),
          Text(
            invoice.dateTime,
            style: TextStyle(color: ext.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          _dashedLine(),
          const SizedBox(height: 16),
          _partyRow(ext, invoice.fromLabel, invoice.fromName, invoice.fromSub),
          const SizedBox(height: 18),
          _partyRow(ext, invoice.toLabel, invoice.toName, invoice.toSub),
          const SizedBox(height: 16),
          _dashedLine(),
          const SizedBox(height: 16),
          _kvRow(ext, "Reference Number", invoice.referenceNumber),
          const SizedBox(height: 8),
          _kvRow(ext, "Transaction Type", invoice.transactionType),
          if (invoice.note != null) ...[
            const SizedBox(height: 8),
            _kvRow(ext, "Note", invoice.note!),
          ],
          if (invoice.items.isNotEmpty) ...[
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ITEMS",
                style: TextStyle(
                  color: ext.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...invoice.items.map((item) => _itemRow(ext, item)),
          ],
        ],
      ),
    );
  }

  Widget _amountBanner(AppThemeExtension ext, InvoiceModel invoice) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            _shopName,
            style: TextStyle(
              color: AppColors.gold.withOpacity(0.6),
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatRupees(invoice.amount),
            style: TextStyle(
              color: ext.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashedLine() {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashCount = (constraints.maxWidth / 8).floor();
          return Row(
            children: List.generate(dashCount, (i) {
              return Expanded(
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.only(right: 4),
                  color: Colors.grey.withOpacity(0.3),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _partyRow(AppThemeExtension ext, String label, String name, String sub) {
    return Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.gold, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: ext.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                name.isEmpty ? "-" : name,
                style: TextStyle(
                  color: ext.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              if (sub.isNotEmpty)
                Text(sub, style: TextStyle(color: ext.textSecondary, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kvRow(AppThemeExtension ext, String key, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(key, style: TextStyle(color: ext.textSecondary, fontSize: 13)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: ext.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemRow(AppThemeExtension ext, InvoiceLineItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ext.cardBg == Colors.white ? Colors.grey.shade50 : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${item.name} · Qty ${item.qty}",
                  style: TextStyle(color: ext.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                if (item.subtitle.isNotEmpty)
                  Text(item.subtitle, style: TextStyle(color: ext.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Text(
            formatRupees(item.totalPrice),
            style: TextStyle(color: ext.textPrimary, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _actionButtonsRow() {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Icons.download_rounded,
            label: "Download",
            filled: false,
            isBusy: _isDownloading,
            onTap: _handleDownload,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            icon: Icons.share_rounded,
            label: "Share",
            filled: true,
            isBusy: _isSharing,
            onTap: _handleShare,
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required bool filled,
    required bool isBusy,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isBusy ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: filled ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: filled ? null : Border.all(color: AppColors.gold),
        ),
        child: isBusy
            ? Center(
                child: SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: filled ? Colors.white : AppColors.gold,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: filled ? Colors.white : AppColors.gold),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: filled ? Colors.white : AppColors.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
