import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/utils/formatters.dart';
import '../models/invoice_model.dart';

/// Builds the PDF version of an invoice/receipt and hands out
/// download/share actions for it. Kept separate from the on-screen
/// InvoiceViewScreen so both always render from the same [InvoiceModel].
class InvoicePdfService {
  static const PdfColor _gold = PdfColor.fromInt(0xFFD4A017);
  static const PdfColor _navy = PdfColor.fromInt(0xFF14213D);
  static const PdfColor _green = PdfColor.fromInt(0xFF1FAA6D);
  static const PdfColor _red = PdfColor.fromInt(0xFFE05D44);
  static const PdfColor _grey = PdfColor.fromInt(0xFF8A8D93);
  static const PdfColor _lightGrey = PdfColor.fromInt(0xFFF5F6FA);

  /// Builds the raw PDF bytes for [invoice]. [shopName] appears as the
  /// letterhead / watermark, [shopSubtitle] as the small line under it
  /// (address, phone, etc).
  static Future<Uint8List> buildPdfBytes(
    InvoiceModel invoice, {
    String shopName = "Sultan Electronics",
    String shopSubtitle = "POS Invoice / Receipt",
  }) async {
    final doc = pw.Document();
    final amountColor = invoice.direction == InvoiceDirection.credit ? _green : _red;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _header(shopName, shopSubtitle),
              pw.SizedBox(height: 18),
              pw.Center(
                child: pw.Container(
                  width: 46,
                  height: 46,
                  decoration: pw.BoxDecoration(
                    color: amountColor,
                    shape: pw.BoxShape.circle,
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      "OK",
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  invoice.statusTitle,
                  style: pw.TextStyle(
                    color: amountColor,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 18),
                decoration: pw.BoxDecoration(
                  color: _lightGrey,
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      formatRupees(invoice.amount),
                      style: pw.TextStyle(
                        fontSize: 26,
                        fontWeight: pw.FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      invoice.dateTime,
                      style: pw.TextStyle(color: _grey, fontSize: 11),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              _dashedDivider(),
              pw.SizedBox(height: 14),
              _partyRow(invoice.fromLabel, invoice.fromName, invoice.fromSub),
              pw.SizedBox(height: 14),
              _partyRow(invoice.toLabel, invoice.toName, invoice.toSub),
              pw.SizedBox(height: 14),
              _dashedDivider(),
              pw.SizedBox(height: 14),
              _kv("Reference Number", invoice.referenceNumber),
              pw.SizedBox(height: 6),
              _kv("Transaction Type", invoice.transactionType),
              if (invoice.note != null) ...[
                pw.SizedBox(height: 6),
                _kv("Note", invoice.note!),
              ],
              if (invoice.items.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text(
                  "ITEMS",
                  style: pw.TextStyle(
                    color: _grey,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                ...invoice.items.map(_itemRow),
              ],
              pw.SizedBox(height: 20),
              pw.Center(
                child: pw.Text(
                  "This is a system generated receipt from $shopName.",
                  style: pw.TextStyle(color: _grey, fontSize: 9),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _header(String shopName, String subtitle) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              shopName,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.Text(
              subtitle,
              style: pw.TextStyle(color: _grey, fontSize: 10),
            ),
          ],
        ),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: pw.BoxDecoration(
            color: _gold,
            borderRadius: pw.BorderRadius.circular(20),
          ),
          child: pw.Text(
            "INVOICE",
            style: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  static const PdfColor _transparent = PdfColor(1, 1, 1, 0);

  static pw.Widget _dashedDivider() {
    return pw.Row(
      children: List.generate(46, (i) {
        return pw.Expanded(
          child: pw.Container(
            height: 1,
            margin: const pw.EdgeInsets.only(right: 2),
            color: i.isEven ? _grey : _transparent,
          ),
        );
      }),
    );
  }

  static pw.Widget _partyRow(String label, String name, String sub) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(color: _grey, fontSize: 11)),
        pw.SizedBox(height: 2),
        pw.Text(
          name.isEmpty ? "-" : name,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
        ),
        if (sub.isNotEmpty)
          pw.Text(sub, style: pw.TextStyle(color: _grey, fontSize: 10)),
      ],
    );
  }

  static pw.Widget _kv(String key, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(key, style: pw.TextStyle(color: _grey, fontSize: 11)),
        pw.Text(
          value,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
        ),
      ],
    );
  }

  static pw.Widget _itemRow(InvoiceLineItem item) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: pw.BoxDecoration(
        color: _lightGrey,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  "${item.name} · Qty ${item.qty}",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                ),
                if (item.subtitle.isNotEmpty)
                  pw.Text(item.subtitle, style: pw.TextStyle(color: _grey, fontSize: 9)),
              ],
            ),
          ),
          pw.Text(
            formatRupees(item.totalPrice),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }

  /// Opens the native share sheet with the invoice PDF attached.
  static Future<void> share(InvoiceModel invoice, {String shopName = "Sultan Electronics"}) async {
    final bytes = await buildPdfBytes(invoice, shopName: shopName);
    await Printing.sharePdf(
      bytes: bytes,
      filename: "invoice_${invoice.invoiceNo}.pdf",
    );
  }

  /// Saves the invoice PDF to the device.
  ///
  /// This used to write straight into [getApplicationDocumentsDirectory],
  /// which on Android/iOS is a sandboxed folder private to this app —
  /// the file *was* being written, but the user could never see or open
  /// it from Files/Downloads, so "Download" looked broken even though it
  /// technically succeeded. We now hand the bytes to the OS's own
  /// print/save sheet (via `printing`, already a dependency) — the user
  /// picks "Save as PDF" and chooses Downloads/Files themselves. This
  /// needs no storage permissions and works the same on Android and iOS.
  ///
  /// Returns true if the user actually saved the file, false if they
  /// cancelled the sheet.
  static Future<bool> download(InvoiceModel invoice, {String shopName = "Sultan Electronics"}) async {
    final bytes = await buildPdfBytes(invoice, shopName: shopName);
    final safeInvoiceNo = invoice.invoiceNo.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: 'invoice_$safeInvoiceNo.pdf',
    );
  }
}
