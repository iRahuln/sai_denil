import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bill_service.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  String? selectedPerson;
  String amountText = '';
  String description = '';

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<BillService>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedPerson,
                    hint: const Text('Select Person'),
                    items: svc.persons.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    onChanged: (v) => setState(() => selectedPerson = v),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Add person',
                  icon: const Icon(Icons.person_add),
                  onPressed: () async {
                    final name = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        String tmp = '';
                        return AlertDialog(
                          title: const Text('Add Person'),
                          content: TextField(
                            decoration: const InputDecoration(labelText: 'Person name'),
                            onChanged: (v) => tmp = v,
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                            ElevatedButton(onPressed: () => Navigator.pop(ctx, tmp), child: const Text('Add')),
                          ],
                        );
                      },
                    );
                    if (name != null && name.trim().isNotEmpty) {
                      await svc.addPerson(name.trim());
                      setState(() {
                        selectedPerson = name.trim();
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Amount (₹)', prefixIcon: Icon(Icons.currency_rupee)),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              onChanged: (v) => setState(() => amountText = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description)),
              onChanged: (v) => setState(() => description = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: (selectedPerson == null || amountText.trim().isEmpty)
                  ? null
                  : () async {
                      final amt = double.tryParse(amountText) ?? 0.0;
                      await svc.addExpense(personName: selectedPerson!, amount: amt, description: description);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense added')));
                      Navigator.pop(context);
                    },
              icon: const Icon(Icons.add),
              label: const Text('Add Expense'),
            )
          ],
        ),
      ),
    );
  }
}
