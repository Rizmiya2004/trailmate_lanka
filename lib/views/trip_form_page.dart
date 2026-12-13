import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/trip_controller.dart';
import '../models/trip.dart';

// Used for both adding a new trip and editing an existing one
class TripFormPage extends StatefulWidget {
  final Trip? trip; // null = add, not null = edit
  const TripFormPage({super.key, this.trip});

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _destination;
  late final TextEditingController _start;
  late final TextEditingController _end;
  late final TextEditingController _budget;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    _title = TextEditingController(text: t?.title ?? '');
    _destination = TextEditingController(text: t?.destination ?? '');
    _start = TextEditingController(text: t?.startDate ?? '');
    _end = TextEditingController(text: t?.endDate ?? '');
    _budget = TextEditingController(
        text: t == null ? '' : t.budget.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _title.dispose();
    _destination.dispose();
    _start.dispose();
    _end.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController c) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(c.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      c.text = picked.toIso8601String().substring(0, 10); // YYYY-MM-DD
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final trip = Trip(
      id: widget.trip?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      destination: _destination.text.trim(),
      startDate: _start.text.trim(),
      endDate: _end.text.trim(),
      budget: double.parse(_budget.text.trim()),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    final controller = context.read<TripController>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final synced = await controller.saveTrip(trip);
      messenger.showSnackBar(SnackBar(
        content: Text(synced
            ? 'Trip saved and synced'
            : 'Saved on this device. It will sync when you are online.'),
        backgroundColor: synced ? Colors.green : Colors.orange,
      ));
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Could not save: $e'),
        backgroundColor: Colors.red,
      ));
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _dateField(String label, TextEditingController c) {
    return TextFormField(
      controller: c,
      readOnly: true,
      onTap: () => _pickDate(c),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.calendar_today),
        border: const OutlineInputBorder(),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Please choose a date';
        if (label == 'End date' &&
            _start.text.isNotEmpty &&
            v.compareTo(_start.text) < 0) {
          return 'End date cannot be before start date';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.trip != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Trip' : 'Add Trip')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Trip title',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a trip title'
                    : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _destination,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  prefixIcon: Icon(Icons.place),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a destination'
                    : null,
              ),
              const SizedBox(height: 15),
              _dateField('Start date', _start),
              const SizedBox(height: 15),
              _dateField('End date', _end),
              const SizedBox(height: 15),
              TextFormField(
                controller: _budget,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Budget (LKR)',
                  prefixIcon: Icon(Icons.payments),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a budget';
                  }
                  final n = double.tryParse(v.trim());
                  if (n == null || n <= 0) {
                    return 'Enter a number greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: Icon(editing ? Icons.update : Icons.save),
                  label: Text(_isSaving
                      ? 'Please wait...'
                      : (editing ? 'Update Trip' : 'Save Trip')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}