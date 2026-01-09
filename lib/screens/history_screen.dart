import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bill_service.dart';
import '../widgets/bill_pdf_generator.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<BillService>(context);
    final format = DateFormat('dd-MM-yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView.builder(
        itemCount: svc.history.length,
        itemBuilder: (context, i) {
          final b = svc.history[i];
          return ListTile(
            title: Text('${b.template} - ${b.itemType}'),
            subtitle: Text('${b.stallNumber} • ${format.format(b.createdAt)}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => BillPdfGeneratorScreen(bill: b)));
                },
              ),
              IconButton(
                icon: const Icon(Icons.print),
                onPressed: () async {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preparing to print...')));
                  try {
                    await svc.reprintBill(b);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sent to printer')));
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Print failed: $e')));
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => svc.deleteBill(b.id),
              ),
            ]),
          );
        },
      ),
    );
  }
}