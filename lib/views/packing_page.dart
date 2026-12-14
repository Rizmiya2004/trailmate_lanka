import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/packing_controller.dart';
import '../models/packing_item.dart';
import '../models/trip.dart';

class PackingPage extends StatelessWidget {
  final Trip trip;
  const PackingPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PackingController(trip.id)..load(),
      child: _PackingView(trip: trip),
    );
  }
}

class _PackingView extends StatelessWidget {
  final Trip trip;
  const _PackingView({required this.trip});

  Future<void> _openForm(BuildContext context, {PackingItem? item}) async {
    final controller = context.read<PackingController>();
    final result = await showDialog<PackingItem>(
      context: context,
      builder: (_) => _PackingDialog(tripId: trip.id, item: item),
    );
    if (result != null) {
      await controller.save(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, PackingItem item) async {
    final controller = context.read<PackingController>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Delete "${item.name}"?'),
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
      await controller.delete(item.id);
    }
  }

  Widget _summary(PackingController controller) {
    final total = controller.items.length;
    final packed = controller.packedCount;
    final ratio = total == 0 ? 0.0 : packed / total;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$packed of $total items packed',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              color: Colors.teal,
              backgroundColor: Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PackingController>();
    final items = controller.items;

    Widget list;
    if (controller.isLoading) {
      list = const Center(child: CircularProgressIndicator());
    } else if (items.isEmpty) {
      list = const Center(child: Text('Nothing to pack yet. Tap Add.'));
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: ListTile(
              leading: Checkbox(
                value: item.isPacked,
                onChanged: (_) => controller.togglePacked(item),
              ),
              title: Text(
                item.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration:
                      item.isPacked ? TextDecoration.lineThrough : null,
                ),
              ),
              trailing: Wrap(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _openForm(context, item: item),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(context, item),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Packing: ${trip.title}')),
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

// Pop-up form for adding or editing one packing item
class _PackingDialog extends StatefulWidget {
  final String tripId;
  final PackingItem? item;
  const _PackingDialog({required this.tripId, this.item});

  @override
  State<_PackingDialog> createState() => _PackingDialogState();
}

class _PackingDialogState extends State<_PackingDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.item?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.item;
    Navigator.pop(
      context,
      PackingItem(
        id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        tripId: widget.tripId,
        name: _name.text.trim(),
        isPacked: old?.isPacked ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Add item' : 'Edit item'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Item name'),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Please enter an item name'
              : null,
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