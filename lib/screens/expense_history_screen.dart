import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/bill_service.dart';

class ExpenseHistoryScreen extends StatelessWidget {
  const ExpenseHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<BillService>(context);
    final exps = svc.expenses;

    // group by year-month key
    final Map<String, List> grouped = {};
    for (var e in exps) {
      final key = '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(e);
    }

    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: const Text('Expense History')),
      body: ListView.builder(
        itemCount: keys.length,
        itemBuilder: (context, i) {
          final key = keys[i];
          final parts = key.split('-');
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final monthLabel = DateFormat('MMMM yyyy').format(DateTime(year, month));
          final list = grouped[key] as List;
          final total = list.fold<double>(0.0, (p, e) => p + (e.amount as double));

          return ExpansionTile(
            leading: const Icon(Icons.calendar_month),
            title: Text('$monthLabel — Total: ₹${total.toStringAsFixed(2)}'),
            children: list.map<Widget>((e) {
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text('${e.personName} — ₹${e.amount.toStringAsFixed(2)}'),
                subtitle: Text('${DateFormat('dd-MM-yyyy').format(e.date)} • ${e.description}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_forever),
                  onPressed: () async {
                    await svc.deleteExpense(e.id);
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
