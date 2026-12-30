import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/installment_customer_model.dart';

class InstallmentCustomerCard extends StatelessWidget {
  final InstallmentCustomerModel data;

  /// Tapping anywhere on the card (or the info icon) opens this
  /// customer's ledger detail (WebView). Kept as one callback so both
  /// entry points behave the same way.
  final VoidCallback? onTap;

  const InstallmentCustomerCard({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: _cardContent(ext),
          ),
        ),
      ),
    );
  }

  Widget _cardContent(AppThemeExtension ext) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF4A5FD6),
                child: Text(
                  data.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            data.customerName.isEmpty ? "Unnamed" : data.customerName,
                            style: TextStyle(
                              color: ext.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          data.accountInfo,
                          style: TextStyle(color: ext.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    _metaLine(ext),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _badge(
                    data.isPaid ? "Paid" : "Unpaid",
                    data.isPaid
                        ? const Color(0xFFD6F0E3)
                        : const Color(0xFFFAD9D3),
                    data.isPaid
                        ? const Color(0xFF1FAA6D)
                        : const Color(0xFFE05D44),
                  ),
                  const SizedBox(height: 5),
                  _badge(
                    data.typeLabel,
                    const Color(0xFFFBE8B8),
                    const Color(0xFFB8860B),
                  ),
                ],
              ),
            ],
          ),
          Divider(height: 18, color: Colors.grey.withOpacity(0.15)),
          Row(
            children: [
              _statColumn(ext, "TOTAL", formatRupees(data.totalAmount), ext.textPrimary),
              _statColumn(ext, "ADVANCE", formatRupees(data.advanceAmount), ext.textPrimary),
              _statColumn(ext, "MONTHLY", formatRupees(data.monthlyInstalment), ext.textPrimary),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _statColumn(
                ext,
                "PENDING",
                "${formatRupees(data.pendingAmount)} (${data.pendingInstallmentsCount})",
                data.pendingAmount == 0 ? const Color(0xFF1FAA6D) : const Color(0xFFE05D44),
                flex: 2,
              ),
              _statColumn(
                ext,
                "REMAINING",
                formatRupees(data.remainingAmount),
                ext.textPrimary,
                flex: 2,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _circleIcon(Icons.info_outline_rounded, ext, onTap),
                  ],
                ),
              ),
            ],
          ),
        ],
    );
  }

  /// Compact line under the name row showing just phone + salesman
  /// (the account number now sits inline next to the name).
  Widget _metaLine(AppThemeExtension ext) {
    final hasPhone = data.customerPhone.trim().isNotEmpty;
    final hasSeller = data.sellerName.trim().isNotEmpty;

    if (!hasPhone && !hasSeller) return const SizedBox.shrink();

    final style = TextStyle(color: ext.textSecondary, fontSize: 10);
    final spans = <InlineSpan>[];

    if (hasPhone) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Icon(Icons.call_outlined, size: 10, color: ext.textSecondary),
      ));
      spans.add(TextSpan(text: " ${data.customerPhone}"));
    }
    if (hasSeller) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: "  ·  "));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Icon(Icons.badge_outlined, size: 10, color: ext.textSecondary),
      ));
      spans.add(TextSpan(text: " ${data.sellerName}"));
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _statColumn(
      AppThemeExtension ext,
      String label,
      String value,
      Color valueColor, {
        int flex = 1,
      }) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: ext.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon, AppThemeExtension ext, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ext.cardBg == Colors.white
              ? Colors.grey.shade100
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 16, color: ext.textSecondary),
      ),
    );
  }
}
