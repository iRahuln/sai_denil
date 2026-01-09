import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/bill_model.dart';
import 'package:flutter/services.dart' show rootBundle;
Future<Uint8List> buildBillPdf(BillModel bill, PdfPageFormat format) async {
  final pdf = pw.Document();
  final nf = NumberFormat.currency(locale: 'en_IN', symbol: '\u20b9');

  // Try to load full-page background image (Yashi Decors bill)
  pw.MemoryImage? bgImage;
  try {
    final data = await rootBundle.load('bills/yashi_decors.jpg');
    bgImage = pw.MemoryImage(data.buffer.asUint8List());
  } catch (_) {
    bgImage = null;
  }

  pdf.addPage(
    pw.Page(
      pageFormat: format,
      margin: pw.EdgeInsets.zero,
      build: (context) {
        // Place the bill background (if available) and overlay the invoice content using absolute/fractional positions
        final w = format.width;
        final h = format.height;

        // Fractional positions — tweak these multipliers to align text exactly on the bill image
        const fxInvoiceNo = 0.74; // 60% from left
        const fyInvoiceNo = 0.205; // 10% from top
        const fxInvoiceDate = 0.435;
        const fyInvoiceDate = 0.205;

        const fxVenue = 0.655;
        const fyVenue = 0.288;

        // Table-like columns (single row) — fractional X positions
        const fxName = 0.05;
        const fxNo = 0.45;
        const fxQty = 0.65;
        const fxDays = 0.75;
        const fxAmount = 0.88;
        const fyItems = 0.35; // Y position for the row

        const fxTotal = 0.78;
        const fyTotal = 0.45;

        return pw.Stack(
          children: [
            if (bgImage != null)
              pw.Positioned(left: 0, top: 0, child: pw.Image(bgImage, width: w, height: h, fit: pw.BoxFit.fill)),

            // If background missing, put a small header
            if (bgImage == null)
              pw.Positioned(left: w * 0.05, top: h * 0.02, child: pw.Text("YASHI DECORS", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold))),

            // Invoice number
            pw.Positioned(left: w * fxInvoiceNo, top: h * fyInvoiceNo, child: pw.Text(" ${bill.invoiceNo}")),
            // Invoice date
            pw.Positioned(left: w * fxInvoiceDate, top: h * fyInvoiceDate, child: pw.Text(" ${DateFormat('dd-MM-yyyy').format(DateTime.now())}")),

            // Venue and Program Date
            pw.Positioned(left: w * fxVenue, top: h * fyVenue, child: pw.Text(" ${bill.venue}")),
            pw.Positioned(left: w * (fxVenue + 0.02), top: h * (fyVenue + 0.024), child: pw.Text(" ${DateFormat('dd-MM-yyyy').format(bill.programDate)}")),

            // Table headers (optional — keep no borders)
            pw.Positioned(left: w * fxName, top: h * (fyItems - 0.03), child: pw.Text("Name", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Positioned(left: w * fxNo, top: h * (fyItems - 0.03), child: pw.Text("No.", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Positioned(left: w * fxQty, top: h * (fyItems - 0.03), child: pw.Text("Qty", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Positioned(left: w * fxDays, top: h * (fyItems - 0.03), child: pw.Text("Days", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Positioned(left: w * fxAmount, top: h * (fyItems - 0.03), child: pw.Text("Amount", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),

            // Single item row (positioned)
            pw.Positioned(left: w * fxName, top: h * fyItems, child: pw.Text(bill.itemType)),
            pw.Positioned(left: w * fxNo, top: h * fyItems, child: pw.Text(bill.stallNumber)),
            pw.Positioned(left: w * fxQty, top: h * fyItems, child: pw.Text("${bill.quantity}")),
            pw.Positioned(left: w * fxDays, top: h * fyItems, child: pw.Text("${bill.days}")),
            pw.Positioned(left: w * fxAmount, top: h * fyItems, child: pw.Text(nf.format(bill.price * bill.quantity * bill.days))),

            // Total
            pw.Positioned(left: w * fxTotal, top: h * fyTotal, child: pw.Text("Total: ${nf.format(bill.price * bill.quantity * bill.days)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),

            // Details and footer
            pw.Positioned(left: w * 0.05, top: h * 0.60, child: pw.Text("Details / Work: _________________________________")),
            pw.Positioned(left: w * 0.40, top: h * 0.92, child: pw.Text("Thank you!", style: const pw.TextStyle(fontSize: 12))),
          ],
        );
      },
    ),
  );

  return pdf.save();
}


class BillPdfGeneratorScreen extends StatelessWidget {
  final BillModel bill;
  const BillPdfGeneratorScreen({Key? key, required this.bill}) : super(key: key);

  Future<Uint8List> _buildPdf(PdfPageFormat format) => buildBillPdf(bill, format);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview & Share Bill 1')),
      body: PdfPreview(
        build: _buildPdf,
        canChangePageFormat: false,
      ),
    );
  }
}

