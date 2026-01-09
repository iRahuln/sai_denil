import 'package:flutter/material.dart';
import 'create_bill_screen.dart'; // Bill 1 (YASHI DECORS)
import 'history_screen.dart';
import 'add_expense_screen.dart';
import 'expense_history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Billing App')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Main Menu",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () {
                // Create bill (go to templates list)
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateBillScreen()));
              },
              child: Row(
                children: const [
                  Icon(Icons.receipt_long),
                  SizedBox(width: 12),
                  Text("1. Create Bill"),
                ],
              ),
            ),
            const SizedBox(height: 12),

            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () {
                // Show bill history
                Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
              },
              child: Row(
                children: const [
                  Icon(Icons.history),
                  SizedBox(width: 12),
                  Text("2. Show Bill History"),
                ],
              ),
            ),
            const SizedBox(height: 12),

            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () {
                // Add expense
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpenseScreen()));
              },
              child: Row(
                children: const [
                  Icon(Icons.attach_money),
                  SizedBox(width: 12),
                  Text("3. Add Expense Tracker"),
                ],
              ),
            ),
            const SizedBox(height: 12),

            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () {
                // Expense history
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ExpenseHistoryScreen()));
              },
              child: Row(
                children: const [
                  Icon(Icons.bar_chart),
                  SizedBox(width: 12),
                  Text("4. Show Expense History"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
