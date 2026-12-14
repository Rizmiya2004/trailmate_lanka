import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/expense_controller.dart';
import '../models/expense.dart';
import '../models/trip.dart';

const List<String> _categories = [
  'Transport',
  'Food',
  'Accommodation',
  'Activities',
  'Other',
];

IconData _categoryIcon(String category) {
  switch (category) {
    case 'Transport':
      return Icons.directions_bus;
    case 'Food':
      return Icons.restaurant;
    case 'Accommodation':
      return Icons.hotel;
    case 'Activities':
      return Icons.local_activity;
    default:
      return Icons.receipt_long;
  }
}

class ExpensePage extends StatelessWidget {
  final Trip trip;
  const ExpensePage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExpenseController(trip.id)..load(),
      child: _ExpenseView(trip: trip),
    );
  }
}

class _ExpenseView extends StatelessWidget {
  final Trip trip;
  const _ExpenseView({required this.trip});

  Future<void> _openForm(BuildContext context, {Expense? expense}) async {
    final controller = context.read<ExpenseController>();
    final result = await showDialog<Expense>(
      context: context,
      builder: (_) => _ExpenseDialog(tripId: trip.id, expense: expense),
    );
    if (result != null) {
      await controller.save(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Expense expense) async {
    final controller = context.read<ExpenseController>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text('Delete "${expense.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await controller.delete(expense.id);
    }
  }

  Widget _summary(ExpenseController controller) {
    final spent = controller.total;
    final ratio = trip.budget <= 0 ? 0.0 : spent / trip.budget;
    final over = spent > trip.budget;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spent LKR ${spent.toStringAsFixed(0)} of '
              'LKR ${trip.budget.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              color: over ? Colors.red : Colors.teal,
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 8),
            Text(
              over
                  ? 'Over budget by LKR ${(spent - trip.budget).toStringAsFixed(0)}'
                  : 'Remaining LKR ${(trip.budget - spent).toStringAsFixed(0)}',
              style: TextStyle(color: over ? Colors.red : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ExpenseController>();
    final expenses = controller.expenses;

    Widget list;
    if (controller.isLoading) {
      list = const Center(child: CircularProgressIndicator());
    } else if (expenses.isEmpty) {
      list = const Center(child: Text('No expenses yet. Tap Add.'));
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: expenses.length,
        itemBuilder: (context, i) {
          final e = expenses[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: ListTile(
              leading: CircleAvatar(child: Icon(_categoryIcon(e.category))),
              title: Text(e.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${e.category} | ${e.date}\n'
                'LKR ${e.amount.toStringAsFixed(0)}',
              ),
              isThreeLine: true,
              trailing: Wrap(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _openForm(context, expense: e),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(context, e),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Expenses: ${trip.title}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          _summary(controller),
          Expanded(child: list),
        ],
      ),
    );
  }
}

// Pop-up form for adding or editing one expense
class _ExpenseDialog extends StatefulWidget {
  final String tripId;
  final Expense? expense;
  const _ExpenseDialog({required this.tripId, this.expense});

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _date;
  late String _category;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _title = TextEditingController(text: e?.title ?? '');
    _amount = TextEditingController(
        text: e == null ? '' : e.amount.toStringAsFixed(0));
    _date = TextEditingController(
        text: e?.date ?? DateTime.now().toIso8601String().substring(0, 10));
    _category = e?.category ?? _categories.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      _date.text = picked.toIso8601String().substring(0, 10);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Expense(
        id: widget.expense?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        tripId: widget.tripId,
        title: _title.text.trim(),
        category: _category,
        amount: double.parse(_amount.text.trim()),
        date: _date.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.expense == null ? 'Add expense' : 'Edit expense'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a description'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Amount (LKR)'),
                validator: (v) {
                  final n = double.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) {
                    return 'Enter a number greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _date,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please choose a date' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}