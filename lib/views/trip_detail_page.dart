import 'package:flutter/material.dart';

import '../models/trip.dart';
import 'expense_page.dart';
import 'itinerary_page.dart';
import 'packing_page.dart';

class TripDetailPage extends StatelessWidget {
  final Trip trip;
  const TripDetailPage({super.key, required this.trip});

  int get _days {
    final s = DateTime.tryParse(trip.startDate);
    final e = DateTime.tryParse(trip.endDate);
    if (s == null || e == null) return 1;
    return e.difference(s).inDays + 1;
  }

  Widget _menuTile(
    BuildContext context,
    IconData icon,
    String label,
    Widget page,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(trip.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.place, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text(
                        trip.destination,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('${trip.startDate} to ${trip.endDate}'),
                  Text('$_days day(s)'),
                  Text('Budget: LKR ${trip.budget.toStringAsFixed(0)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _menuTile(
            context,
            Icons.map,
            'Itinerary',
            ItineraryPage(trip: trip),
          ),
          _menuTile(
            context,
            Icons.payments,
            'Expenses',
            ExpensePage(trip: trip),
          ),
          _menuTile(
            context,
            Icons.luggage,
            'Packing list',
            PackingPage(trip: trip),
          ),
        ],
      ),
    );
  }
}