import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/bill_model.dart';

/// Build PDF for invoice based on template type
Future<Uint8List> buildBillPdf(BillModel bill, PdfPageFormat format) async {
  // Route to appropriate template generator
  if (bill.template == 'SAI_LIGHTING') {
    return _buildSaiLightingPdf(bill, format);
  } else {
    return _buildYashiDecorsPdf(bill, format);
  }
}

/// Sai Lighting Invoice PDF
Future<Uint8List> _buildSaiLightingPdf(
    BillModel bill, PdfPageFormat format) async {
  final pdf = pw.Document();
  final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  final dateFormat = DateFormat('dd-MM-yyyy');

  // Try to load background image
  pw.MemoryImage? bgImage;
  try {
    final data = await rootBundle.load('bills/SAI_GST.jpg');
    bgImage = pw.MemoryImage(data.buffer.asUint8List());
  } catch (_) {
    bgImage = null;
  }

  // Load fonts
  final fontData = await PdfGoogleFonts.notoSansRegular();
  final boldFontData = await PdfGoogleFonts.notoSansBold();

  pdf.addPage(
    pw.Page(
      pageFormat: format,
      margin: pw.EdgeInsets.zero,
      theme: pw.ThemeData.withFont(
        base: fontData,
        bold: boldFontData,
      ),
      build: (context) {
        final w = format.width;
        final h = format.height;

        return pw.Stack(
          children: [
            // Background image
            if (bgImage != null)
              pw.Positioned(
                left: 0,
                top: 0,
                child:
                    pw.Image(bgImage, width: w, height: h, fit: pw.BoxFit.fill),
              ),

            // Fallback header if no background
            if (bgImage == null)
              pw.Positioned(
                left: w * 0.05,
                top: h * 0.02,
                child: pw.Text(
                  'SAI LIGHTING - INVOICE',
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
              ),

            // Invoice Number
            pw.Positioned(
              left: w * 0.72,
              top: h * 0.155,
              child: pw.Text('${bill.invoiceNumber}'),
            ),

            // Invoice Date
            pw.Positioned(
              left: w * 0.72,
              top: h * 0.175,
              child: pw.Text(dateFormat.format(bill.invoiceDate)),
            ),

            // Customer Name
            pw.Positioned(
              left: w * 0.15,
              top: h * 0.22,
              child: pw.Text(bill.customerName),
            ),

            // Customer Address
            if (bill.customerAddress.isNotEmpty)
              pw.Positioned(
                left: w * 0.15,
                top: h * 0.245,
                child: pw.SizedBox(
                  width: w * 0.5,
                  child: pw.Text(
                    bill.customerAddress,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
              ),

            // Line items (table area)
            ..._buildLineItemsPositioned(bill, w, h, 0.32, currencyFormat),

            // Total
            pw.Positioned(
              left: w * 0.70,
              top: h * 0.60,
              child: pw.Text(
                'Total: ${currencyFormat.format(bill.totalAmount)}',
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
              ),
            ),
          ],
        );
      },
    ),
  );

  return pdf.save();
}

/// Yashi Decors Invoice PDF
Future<Uint8List> _buildYashiDecorsPdf(
    BillModel bill, PdfPageFormat format) async {
  final pdf = pw.Document();
  final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  final dateFormat = DateFormat('dd-MM-yyyy');

  // Try to load background image
  pw.MemoryImage? bgImage;
  try {
    final data = await rootBundle.load('bills/yashi_decors.jpg');
    bgImage = pw.MemoryImage(data.buffer.asUint8List());
  } catch (_) {
    bgImage = null;
  }

  // Load fonts
  final fontData = await PdfGoogleFonts.notoSansRegular();
  final boldFontData = await PdfGoogleFonts.notoSansBold();

  pdf.addPage(
    pw.Page(
      pageFormat: format,
      margin: pw.EdgeInsets.zero,
      theme: pw.ThemeData.withFont(
        base: fontData,
        bold: boldFontData,
      ),
      build: (context) {
        final w = format.width;
        final h = format.height;

        return pw.Stack(
          children: [
            // Background image
            if (bgImage != null)
              pw.Positioned(
                left: 0,
                top: 0,
                child:
                    pw.Image(bgImage, width: w, height: h, fit: pw.BoxFit.fill),
              ),

            // Fallback header if no background
            if (bgImage == null)
              pw.Positioned(
                left: w * 0.05,
                top: h * 0.02,
                child: pw.Text(
                  'YASHI DECORS - INVOICE',
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
              ),

            // Invoice Number
            pw.Positioned(
              left: w * 0.74,
              top: h * 0.205,
              child: pw.Text('${bill.invoiceNumber}'),
            ),

            // Invoice Date
            pw.Positioned(
              left: w * 0.435,
              top: h * 0.205,
              child: pw.Text(dateFormat.format(bill.invoiceDate)),
            ),

            // Customer Name
            pw.Positioned(
              left: w * 0.15,
              top: h * 0.245,
              child: pw.Text(bill.customerName),
            ),

            // Customer Address
            if (bill.customerAddress.isNotEmpty)
              pw.Positioned(
                left: w * 0.655,
                top: h * 0.288,
                child: pw.SizedBox(
                  width: w * 0.3,
                  child: pw.Text(
                    bill.customerAddress,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
              ),

            // Line items table
            ..._buildLineItemsPositioned(bill, w, h, 0.35, currencyFormat),

            // Total
            pw.Positioned(
              left: w * 0.70,
              top: h * 0.55,
              child: pw.Text(
                'Total: ${currencyFormat.format(bill.totalAmount)}',
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
              ),
            ),

            // Thank you footer
            pw.Positioned(
              left: w * 0.40,
              top: h * 0.92,
              child: pw.Text(
                'Thank you for your business!',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ),
          ],
        );
      },
    ),
  );

  return pdf.save();
}

/// Build positioned line items for PDF
List<pw.Positioned> _buildLineItemsPositioned(
  BillModel bill,
  double w,
  double h,
  double startY,
  NumberFormat currencyFormat,
) {
  final items = <pw.Positioned>[];
  const lineHeight = 0.025; // Height per line item row

  // Table headers
  items.add(pw.Positioned(
    left: w * 0.05,
    top: h * (startY - 0.03),
    child: pw.Text('Description',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
  ));
  items.add(pw.Positioned(
    left: w * 0.45,
    top: h * (startY - 0.03),
    child: pw.Text('Qty',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
  ));
  items.add(pw.Positioned(
    left: w * 0.55,
    top: h * (startY - 0.03),
    child: pw.Text('Rate',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
  ));
  items.add(pw.Positioned(
    left: w * 0.75,
    top: h * (startY - 0.03),
    child: pw.Text('Amount',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
  ));

  // Line item rows
  for (int i = 0; i < bill.lineItems.length && i < 10; i++) {
    final item = bill.lineItems[i];
    final y = startY + (i * lineHeight);

    items.add(pw.Positioned(
      left: w * 0.05,
      top: h * y,
      child: pw.SizedBox(
        width: w * 0.38,
        child:
            pw.Text(item.description, style: const pw.TextStyle(fontSize: 10)),
      ),
    ));
    items.add(pw.Positioned(
      left: w * 0.45,
      top: h * y,
      child:
          pw.Text('${item.quantity}', style: const pw.TextStyle(fontSize: 10)),
    ));
    items.add(pw.Positioned(
      left: w * 0.55,
      top: h * y,
      child: pw.Text(currencyFormat.format(item.rate),
          style: const pw.TextStyle(fontSize: 10)),
    ));
    items.add(pw.Positioned(
      left: w * 0.75,
      top: h * y,
      child: pw.Text(currencyFormat.format(item.amount),
          style: const pw.TextStyle(fontSize: 10)),
    ));
  }

  return items;
}

/// PDF Preview and Share screen
class BillPdfGeneratorScreen extends StatelessWidget {
  final BillModel bill;

  const BillPdfGeneratorScreen({Key? key, required this.bill})
      : super(key: key);

  Future<Uint8List> _buildPdf(PdfPageFormat format) =>
      buildBillPdf(bill, format);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice #${bill.invoiceNumber}'),
        elevation: 0,
      ),
      body: PdfPreview(
        build: _buildPdf,
        canChangePageFormat: false,
        allowSharing: true,
        allowPrinting: true,
        pdfFileName: 'invoice_${bill.invoiceNumber}.pdf',
      ),
    );
  }
}
