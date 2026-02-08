import 'package:flutter/material.dart';
import 'expense_tracker_screen.dart';
class BudgetPlannerScreen extends StatefulWidget {
  final double walletBudget; // My Wallet theke asha amount

  const BudgetPlannerScreen({super.key, required this.walletBudget});

  @override
  State<BudgetPlannerScreen> createState() => _BudgetPlannerScreenState();
}

class _BudgetPlannerScreenState extends State<BudgetPlannerScreen> {
  // Mock expenses list
  final List<Map<String, dynamic>> _expenses = [
    {"title": "Hotel Booking", "amount": 500.0, "icon": Icons.hotel},
    {"title": "Flight Ticket", "amount": 1200.0, "icon": Icons.flight},
  ];

  // Total expense calculate korar logic
  double get _totalExpense => _expenses.fold(0, (sum, item) => sum + item['amount']);

  void _addExpense() {
    TextEditingController titleController = TextEditingController();
    TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: "Expense Title")),
            TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: "Amount")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty && amountController.text.isNotEmpty) {
                setState(() {
                  _expenses.add({
                    "title": titleController.text,
                    "amount": double.parse(amountController.text),
                    "icon": Icons.category,
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double balance = widget.walletBudget - _totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Budget Planner", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF3285E1),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // --- TOP SECTION: BUDGET COMPARISON ---
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF3285E1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem("Total Budget", widget.walletBudget, Colors.white70),
                _buildSummaryItem("Expenses", _totalExpense, Colors.orangeAccent),
                _buildSummaryItem("Balance", balance, balance < 0 ? Colors.redAccent : Colors.greenAccent),
              ],
            ),
          ),

          // --- EXPENSE TRACKER SECTION ---
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text("Expense Tracker", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),

                // Expense Items List
                ..._expenses.map((expense) => ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.blue.withOpacity(0.1), child: Icon(expense['icon'], color: Colors.blue)),
                  title: Text(expense['title']),
                  trailing: Text("-\$${expense['amount']}", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                )),

                const SizedBox(height: 20),

                // Plus option only in Expense Tracker
                Center(
                  child: IconButton(
                    icon: const CircleAvatar(
                      radius: 30,
                      backgroundColor: Color(0xFF00D2A0),
                      child: Icon(Icons.add, color: Colors.white, size: 30),
                    ),
                    onPressed: _addExpense,
                  ),
                ),
                const Center(child: Text("Add Expense", style: TextStyle(color: Colors.grey))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
        const SizedBox(height: 5),
        Text("\$${amount.toStringAsFixed(0)}", style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}