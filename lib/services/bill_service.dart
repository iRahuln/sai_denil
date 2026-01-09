import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../models/bill_model.dart';
import '../models/expense_model.dart';
import '../widgets/bill_pdf_generator.dart';

/// Available invoice templates
enum InvoiceTemplate {
  saiLighting('SAI_LIGHTING', 'Sai Lighting Invoice'),
  yashiDecors('YASHI_DECORS', 'Yashi Decors Invoice');

  final String code;
  final String displayName;
  const InvoiceTemplate(this.code, this.displayName);
}

class BillService extends ChangeNotifier {
  final Box _box = Hive.box('bills_box');

  List<BillModel> _history = [];
  List<ExpenseModel> _expenses = [];

  List<BillModel> get history => _history.where((b) => !b.isDeleted).toList();
  List<ExpenseModel> get expenses => _expenses;

  /// Current invoice number counter (persisted)
  int _invoiceCounter = 0;
  int get nextInvoiceNumber => _invoiceCounter + 1;

  BillService() {
    _loadData();
  }

  void _loadData() {
    // Load invoice counter
    _invoiceCounter = _box.get('invoice_counter', defaultValue: 0);

    // Load bills
    final rawBills = _box.get('bills', defaultValue: []);
    _history =
        (rawBills as List).map((e) => BillModel.fromMap(Map.from(e))).toList();

    // Load expenses
    final rawExp = _box.get('expenses', defaultValue: []);
    _expenses =
        (rawExp as List).map((e) => ExpenseModel.fromMap(Map.from(e))).toList();

    notifyListeners();
  }

  /// Generate the next sequential invoice number
  Future<int> _getNextInvoiceNumber() async {
    _invoiceCounter++;
    await _box.put('invoice_counter', _invoiceCounter);
    return _invoiceCounter;
  }

  /// Calculate line item amount
  double calculateLineItemAmount(double quantity, double rate) {
    return quantity * rate;
  }

  /// Calculate total from line items
  double calculateTotal(List<LineItem> lineItems) {
    return lineItems.fold(0.0, (sum, item) => sum + item.amount);
  }

  /// Save a new bill/invoice
  Future<BillModel> saveBill({
    required String template,
    required DateTime invoiceDate,
    required String customerName,
    String customerAddress = '',
    required List<LineItem> lineItems,
  }) async {
    final invoiceNumber = await _getNextInvoiceNumber();
    final id =
        '${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}';

    final totalAmount = calculateTotal(lineItems);

    BillModel bill = BillModel(
      id: id,
      template: template,
      createdAt: DateTime.now(),
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      customerName: customerName,
      customerAddress: customerAddress,
      lineItems: lineItems,
      totalAmount: totalAmount,
    );

    // Generate and save PDF
    try {
      final bytes = await buildBillPdf(bill, PdfPageFormat.a4);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/invoice_${bill.invoiceNumber}.pdf');
      await file.writeAsBytes(bytes);

      bill = bill.copyWith(pdfPath: file.path);
    } catch (e) {
      debugPrint('PDF generation failed: $e');
    }

    _history.insert(0, bill);
    await _box.put('bills', _history.map((e) => e.toMap()).toList());
    notifyListeners();

    return bill;
  }

  /// Soft delete a bill (PRD requirement)
  Future<void> deleteBill(String id) async {
    final index = _history.indexWhere((b) => b.id == id);
    if (index != -1) {
      _history[index] = _history[index].copyWith(isDeleted: true);
      await _box.put('bills', _history.map((e) => e.toMap()).toList());
      notifyListeners();
    }
  }

  /// Reprint/regenerate PDF for a bill
  Future<void> reprintBill(BillModel bill) async {
    Uint8List bytes;

    if (bill.pdfPath != null) {
      final file = File(bill.pdfPath!);
      if (await file.exists()) {
        bytes = await file.readAsBytes();
      } else {
        bytes = await buildBillPdf(bill, PdfPageFormat.a4);
      }
    } else {
      bytes = await buildBillPdf(bill, PdfPageFormat.a4);
    }

    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  /// Add a new expense
  Future<void> addExpense({
    required double amount,
    required String description,
    DateTime? date,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final expense = ExpenseModel(
      id: id,
      amount: amount,
      description: description,
      date: date ?? DateTime.now(),
    );

    _expenses.insert(0, expense);
    await _box.put('expenses', _expenses.map((e) => e.toMap()).toList());
    notifyListeners();
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    await _box.put('expenses', _expenses.map((e) => e.toMap()).toList());
    notifyListeners();
  }

  /// Get monthly expense total
  double getMonthlyTotal(int year, int month) {
    return _expenses
        .where((e) => e.date.year == year && e.date.month == month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
