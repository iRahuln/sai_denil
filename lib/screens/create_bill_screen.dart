import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bill_service.dart';
import '../widgets/bill_pdf_generator.dart';

class CreateBillScreen extends StatefulWidget {
  const CreateBillScreen({Key? key}) : super(key: key);

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  String? selectedStall;
  String? selectedItem;
  String? selectedTemplate;
  int quantity = 1;
  int days = 1;
  String venue = '';
  DateTime? programDate;

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<BillService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Bill 1 - YASHI DECORS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedStall,
              hint: const Text('Select Stall Number'),
              items: svc.stalls
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => selectedStall = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedItem,
              hint: const Text('Select Item Type'),
              items: svc.itemPrices.keys
                  .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                          '$s (₹${svc.itemPrices[s]!.toStringAsFixed(0)})')))
                  .toList(),
              onChanged: (v) => setState(() => selectedItem = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
              initialValue: quantity.toString(),
              onChanged: (v) =>
                  setState(() => quantity = int.tryParse(v) ?? 1),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Days'),
              keyboardType: TextInputType.number,
              initialValue: days.toString(),
              onChanged: (v) => setState(() => days = int.tryParse(v) ?? 1),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Venue'),
              onChanged: (v) => setState(() => venue = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(programDate == null
                      ? 'Select Program Date'
                      : 'Program Date: ${programDate!.day}-${programDate!.month}-${programDate!.year}'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => programDate = picked);
                    }
                  },
                  child: const Text('Pick Date'),
                )
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (selectedStall == null ||
                      selectedItem == null ||
                      venue.isEmpty ||
                      programDate == null)
                  ? null
                  : () async {
                      final invoiceNo =
                          'INV-${DateTime.now().millisecondsSinceEpoch}';
                      await svc.saveBill(
                        stall: selectedStall!,
                        item: selectedItem!,
                        template: "YASHI DECORS",
                        quantity: quantity,
                        days: days,
                        venue: venue,
                        programDate: programDate!,
                        invoiceNo: invoiceNo,
                      );
                      final last = svc.history.first;
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => BillPdfGeneratorScreen(bill: last)),
                      );
                    },
              child: const Text('Generate Bill'),
            )
          ],
        ),
      ),
    );
  }
}
