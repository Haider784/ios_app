import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/net_sale_list_model.dart';

/// Displays one sale slip/invoice. A slip can contain multiple products
/// (`sale_products` in the API) — this card lists up to [maxVisibleItems]
/// of them and reveals the rest behind a "Read more" toggle.
class SaleSlipCard extends StatefulWidget {
  final SaleSlipModel slip;
  final int maxVisibleItems;
  final VoidCallback? onViewInvoice;

  const SaleSlipCard({
    super.key,
    required this.slip,
    this.maxVisibleItems = 4,
    this.onViewInvoice,
  });

  @override
  State<SaleSlipCard> createState() => _SaleSlipCardState();
}

class _SaleSlipCardState extends State<SaleSlipCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    final slip = widget.slip;
    final products = slip.products;
    final totalItemCount = products.length;
    final hasMore = totalItemCount > widget.maxVisibleItems;
    final visibleProducts = (_expanded || !hasMore)
        ? products
        : products.take(widget.maxVisibleItems).toList();
    final hiddenCount = totalItemCount - visibleProducts.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF4A5FD6),
                child: Text(
                  initialsFromName(slip.customerName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slip.customerName,
                      style: TextStyle(
                        color: ext.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      formatSlipDate(slip.dateAdded),
                      style: TextStyle(color: ext.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _slipNoBadge(),
              const SizedBox(width: 8),
              _viewInvoiceButton(ext),
            ],
          ),
          const SizedBox(height: 12),
          ...visibleProducts.map((p) => _productRow(ext, p)),
          if (hasMore) ...[
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Text(
                      _expanded ? "Show less" : "Read more (+$hiddenCount item${hiddenCount == 1 ? '' : 's'})",
                      style: const TextStyle(
                        color: Color(0xFF4A5FD6),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: const Color(0xFF4A5FD6),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TOTAL (${slip.quantity} item${slip.quantity == 1 ? '' : 's'})",
                    style: TextStyle(
                      color: ext.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Rs. ${slip.itemsPrice.toStringAsFixed(0)}",
                    style: TextStyle(
                      color: ext.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slipNoBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E4FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long_rounded, size: 13, color: Color(0xFF4A5FD6)),
          const SizedBox(width: 4),
          Text(
            "#${widget.slip.slipNo}",
            style: const TextStyle(
              color: Color(0xFF4A5FD6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewInvoiceButton(AppThemeExtension ext) {
    return GestureDetector(
      onTap: widget.onViewInvoice,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ext.cardBg == Colors.white
              ? Colors.grey.shade100
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.visibility_outlined, size: 16, color: ext.textSecondary),
      ),
    );
  }

  Widget _productRow(AppThemeExtension ext, SaleProductModel product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: ext.cardBg == Colors.white
            ? Colors.grey.shade50
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: iconBgForProduct(product.productName),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              iconForProduct(product.productName),
              color: iconColorForProduct(product.productName),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${product.productName} · Qty ${product.quantity}",
                  style: TextStyle(
                    color: ext.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  product.modelName,
                  style: TextStyle(color: ext.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            "Rs. ${product.totalPrice.toStringAsFixed(0)}",
            style: TextStyle(
              color: ext.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
