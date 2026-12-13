import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/trip_controller.dart';
import '../models/trip.dart';
import 'trip_form_page.dart';
import 'trip_detail_page.dart';

class TripListPage extends StatefulWidget {
  const TripListPage({super.key});

  @override
  State<TripListPage> createState() => _TripListPageState();
}

class _TripListPageState extends State<TripListPage> {
  @override
  void initState() {
    super.initState();
    final controller = context.read<TripController>();
    Future.microtask(controller.loadTrips);
  }

  Future<void> _confirmDelete(Trip trip) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Delete "${trip.title}"?'),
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
    if (confirm != true || !mounted) return;

    final synced = await context.read<TripController>().deleteTrip(trip.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          synced
              ? 'Trip deleted'
              : 'Deleted on this device. It will sync when you are online.',
        ),
      ),
    );
  }

  Widget _buildTripCard(Trip trip) {
    final syncNote = trip.isSynced ? '' : '  (not synced)';
    final budgetText = trip.budget.toStringAsFixed(0);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.hiking)),
        title: Text(
          trip.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${trip.destination}\n'
          '${trip.startDate} to ${trip.endDate}\n'
          'Budget: LKR $budgetText$syncNote',
        ),
                onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TripDetailPage(trip: trip)),
        ),
        isThreeLine: true,
        trailing: Wrap(
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TripFormPage(trip: trip),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(trip),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TripController>();
    final trips = controller.trips;

    Widget content;
    if (controller.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (trips.isEmpty) {
      content = const Center(child: Text('No trips yet. Tap Add Trip.'));
    } else {
      content = ListView.builder(
        itemCount: trips.length,
        itemBuilder: (context, i) => _buildTripCard(trips[i]),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trips'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(
              controller.isOnline ? Icons.cloud_done : Icons.cloud_off,
              color: controller.isOnline ? Colors.white : Colors.amber,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TripFormPage()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Trip'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: controller.search,
              decoration: const InputDecoration(
                hintText: 'Search by title or destination',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}