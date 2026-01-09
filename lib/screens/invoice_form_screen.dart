import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/bill_model.dart';
import '../services/bill_service.dart';
import '../widgets/bill_pdf_generator.dart';

/// Invoice form screen (No GST)
class InvoiceFormScreen extends StatefulWidget {
  final InvoiceTemplate template;

  const InvoiceFormScreen({Key? key, required this.template}) : super(key: key);

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Invoice metadata
  DateTime _invoiceDate = DateTime.now();

  // Customer details
  final _customerNameController = TextEditingController();
  final _customerAddressController = TextEditingController();

  // Line items
  List<_LineItemData> _lineItems = [_LineItemData()];

  // Calculated values
  double _total = 0.0;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerAddressController.dispose();
    for (var item in _lineItems) {
      item.dispose();
    }
    super.dispose();
  }

  void _recalculate() {
    double total = 0.0;
    for (var item in _lineItems) {
      final qty = double.tryParse(item.quantityController.text) ?? 0;
      final rate = double.tryParse(item.rateController.text) ?? 0;
      item.amount = qty * rate;
      total += item.amount;
    }

    setState(() {
      _total = total;
    });
  }

  void _addLineItem() {
    setState(() {
      _lineItems.add(_LineItemData());
    });
  }

  void _removeLineItem(int index) {
    if (_lineItems.length > 1) {
      setState(() {
        _lineItems[index].dispose();
        _lineItems.removeAt(index);
      });
      _recalculate();
    }
  }

  Future<void> _generateBill() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if at least one line item has data
    bool hasValidLineItem = _lineItems.any((item) =>
        item.descriptionController.text.isNotEmpty &&
        (double.tryParse(item.quantityController.text) ?? 0) > 0 &&
        (double.tryParse(item.rateController.text) ?? 0) > 0);

    if (!hasValidLineItem) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one line item')),
      );
      return;
    }

    final svc = Provider.of<BillService>(context, listen: false);

    // Build line items list
    final lineItems = _lineItems
        .where((item) => item.descriptionController.text.isNotEmpty)
        .map((item) => LineItem(
              description: item.descriptionController.text,
              hsnSacCode: item.hsnSacController.text,
              quantity: double.tryParse(item.quantityController.text) ?? 0,
              rate: double.tryParse(item.rateController.text) ?? 0,
              amount: item.amount,
            ))
        .toList();

    try {
      final bill = await svc.saveBill(
        template: widget.template.code,
        invoiceDate: _invoiceDate,
        customerName: _customerNameController.text,
        customerAddress: _customerAddressController.text,
        lineItems: lineItems,
      );

      // Navigate to PDF preview
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BillPdfGeneratorScreen(bill: bill),
          ),
        );
        Navigator.pop(context); // Return to home after preview
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating bill: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<BillService>(context);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.template.displayName),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Invoice Number (read-only, auto-generated)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Invoice Number:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '#${svc.nextInvoiceNumber}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Invoice Date
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Invoice Date'),
                subtitle: Text(DateFormat('dd MMM yyyy').format(_invoiceDate)),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _invoiceDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() => _invoiceDate = picked);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Customer Details Section
            const Text(
              'Customer Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _customerNameController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name *',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customerAddressController,
                      decoration: const InputDecoration(
                        labelText: 'Address (optional)',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Line Items Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Line Items',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _addLineItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Line items list
            ...List.generate(_lineItems.length, (index) {
              final item = _lineItems[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Item ${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          if (_lineItems.length > 1)
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => _removeLineItem(index),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: item.descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description *',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: item.hsnSacController,
                              decoration: const InputDecoration(
                                labelText: 'HSN/SAC (optional)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: item.quantityController,
                              decoration: const InputDecoration(
                                labelText: 'Qty *',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _recalculate(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: item.rateController,
                              decoration: const InputDecoration(
                                labelText: 'Rate (₹) *',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _recalculate(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Text(
                                'Amount: ${currencyFormat.format(item.amount)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            // Total Section
            Card(
              color: Colors.indigo[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      currencyFormat.format(_total),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Generate Bill Button
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _generateBill,
                icon: const Icon(Icons.receipt_long),
                label: const Text(
                  'Generate Invoice',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Helper class to manage line item form state
class _LineItemData {
  final descriptionController = TextEditingController();
  final hsnSacController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final rateController = TextEditingController(text: '0');
  double amount = 0.0;

  void dispose() {
    descriptionController.dispose();
    hsnSacController.dispose();
    quantityController.dispose();
    rateController.dispose();
  }
}
