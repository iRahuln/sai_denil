import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import '../models/bill_model.dart';
import '../models/expense_model.dart';
import '../widgets/bill_pdf_generator.dart';

class BillService extends ChangeNotifier {
  final Box _box = Hive.box('bills_box');

  // Predefined stalls and items with prices
  final List<String> stalls = ['Stall 1', 'Stall 2', 'Stall 3', 'Stall 4'];

  final Map<String, double> itemPrices = {
    'Tea': 20.0,
    'Coffee': 30.0,
    'Sandwich': 60.0,
    'Pastry': 40.0,
  };

  final List<String> templates = ['YASHI DECORS', 'Template B', 'Template C', 'Template D'];

  List<BillModel> _history = [];
  List<ExpenseModel> _expenses = [];

  List<ExpenseModel> get expenses => _expenses;

  // persons list for expense assignment; persisted in Hive under key 'persons'
  List<String> _persons = [];

  List<String> get persons => _persons.isNotEmpty ? _persons : stalls;

  Future<void> addPerson(String name) async {
    if (name.trim().isEmpty) return;
    _persons.insert(0, name.trim());
    await _box.put('persons', _persons);
    notifyListeners();
  }

  Future<void> deletePerson(String name) async {
    _persons.removeWhere((p) => p == name);
    await _box.put('persons', _persons);
    notifyListeners();
  }

  List<BillModel> get history => _history;

  BillService() {
    _loadHistory();
  }

  void _loadHistory() {
    final raw = _box.get('bills', defaultValue: []);
    _history = (raw as List).map((e) => BillModel.fromMap(Map.from(e))).toList();
    // load expenses as well
    final rawExp = _box.get('expenses', defaultValue: []);
    _expenses = (rawExp as List).map((e) => ExpenseModel.fromMap(Map.from(e))).toList();
    // load persons
    final rawPersons = _box.get('persons', defaultValue: []);
    _persons = (rawPersons as List).map((e) => e.toString()).toList();
    notifyListeners();
  }

  Future<void> addExpense({required String personName, required double amount, required String description}) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final exp = ExpenseModel(id: id, personName: personName, amount: amount, description: description);
    _expenses.insert(0, exp);
    await _box.put('expenses', _expenses.map((e) => e.toMap()).toList());
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    await _box.put('expenses', _expenses.map((e) => e.toMap()).toList());
    notifyListeners();
  }

  Future<void> saveBill({
    required String stall,
    required String item,
    required String template,
    required int quantity,
    required int days,
    required String venue,
    required DateTime programDate,
    required String invoiceNo,
  }) async {
    final price = itemPrices[item] ?? 0.0;
    final id = DateTime.now().millisecondsSinceEpoch.toString() + Random().nextInt(999).toString();
    final bill = BillModel(
      id: id,
      stallNumber: stall,
      itemType: item,
      price: price,
      template: template,
      createdAt: DateTime.now(),
      quantity: quantity,
      days: days,
      venue: venue,
      programDate: programDate,
      invoiceNo: invoiceNo,
    );

    // generate and save PDF to local documents
    try {
      final bytes = await buildBillPdf(bill, PdfPageFormat.a4);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/${bill.id}.pdf');
      await file.writeAsBytes(bytes);
      // assign pdf path
      final billWithPdf = BillModel(
        id: bill.id,
        stallNumber: bill.stallNumber,
        itemType: bill.itemType,
        price: bill.price,
        template: bill.template,
        createdAt: bill.createdAt,
        quantity: bill.quantity,
        days: bill.days,
        venue: bill.venue,
        programDate: bill.programDate,
        invoiceNo: bill.invoiceNo,
        pdfPath: file.path,
      );
      _history.insert(0, billWithPdf);
    } catch (e) {
      // fallback to saving without pdf
      _history.insert(0, bill);
    }
    await _box.put('bills', _history.map((e) => e.toMap()).toList());
    notifyListeners();
  }

  /// Reprint a bill by loading saved PDF and sending to printer. If the
  /// saved PDF is missing, regenerate it and then print.
  Future<void> reprintBill(BillModel bill) async {
    // Ensure we have non-null bytes to send to the printer
    Uint8List bytes;
    if (bill.pdfPath != null) {
      final f = File(bill.pdfPath!);
      if (await f.exists()) {
        bytes = await f.readAsBytes();
      } else {
        bytes = await buildBillPdf(bill, PdfPageFormat.a4);
      }
    } else {
      bytes = await buildBillPdf(bill, PdfPageFormat.a4);
    }

    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  Future<void> deleteBill(String id) async {
    _history.removeWhere((b) => b.id == id);
    await _box.put('bills', _history.map((e) => e.toMap()).toList());
    notifyListeners();
  }
}
