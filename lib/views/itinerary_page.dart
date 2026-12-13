import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/itinerary_controller.dart';
import '../models/itinerary_item.dart';
import '../models/trip.dart';

class ItineraryPage extends StatelessWidget {
  final Trip trip;
  const ItineraryPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ItineraryController(trip.id)..load(),
      child: _ItineraryView(trip: trip),
    );
  }
}

class _ItineraryView extends StatelessWidget {
  final Trip trip;
  const _ItineraryView({required this.trip});

  Future<void> _openForm(BuildContext context, {ItineraryItem? item}) async {
    final controller = context.read<ItineraryController>();
    final result = await showDialog<ItineraryItem>(
      context: context,
      builder: (_) => _ItemDialog(tripId: trip.id, item: item),
    );
    if (result != null) {
      await controller.save(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ItineraryItem item) async {
    final controller = context.read<ItineraryController>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete activity?'),
        content: Text('Delete "${item.title}"?'),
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

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ItineraryController>();
    final items = controller.items;

    Widget content;
    if (controller.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (items.isEmpty) {
      content = const Center(child: Text('No activities yet. Tap Add.'));
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: ListTile(
              leading: Checkbox(
                value: item.isDone,
                onChanged: (_) => controller.toggleDone(item),
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration:
                      item.isDone ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                item.notes.isEmpty
                    ? 'Day ${item.day}'
                    : 'Day ${item.day}\n${item.notes}',
              ),
              isThreeLine: item.notes.isNotEmpty,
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
      appBar: AppBar(title: Text('Itinerary: ${trip.title}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: content,
    );
  }
}

// Pop-up form for adding or editing one activity
class _ItemDialog extends StatefulWidget {
  final String tripId;
  final ItineraryItem? item;
  const _ItemDialog({required this.tripId, this.item});

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _day;
  late final TextEditingController _title;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _day = TextEditingController(text: i == null ? '1' : '${i.day}');
    _title = TextEditingController(text: i?.title ?? '');
    _notes = TextEditingController(text: i?.notes ?? '');
  }

  @override
  void dispose() {
    _day.dispose();
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.item;
    Navigator.pop(
      context,
      ItineraryItem(
        id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        tripId: widget.tripId,
        day: int.parse(_day.text.trim()),
        title: _title.text.trim(),
        notes: _notes.text.trim(),
        isDone: old?.isDone ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Add activity' : 'Edit activity'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _day,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Day number'),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 1) return 'Enter a day of 1 or more';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Activity'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter an activity'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                decoration:
                    const InputDecoration(labelText: 'Notes (optional)'),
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