import 'package:flutter/material.dart';

import 'trip_list_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TrailMate Lanka')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.hiking, size: 80, color: Colors.teal),
            const SizedBox(height: 16),
            const Text('Plan your trip', style: TextStyle(fontSize: 22)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TripListPage()),
              ),
              icon: const Icon(Icons.list),
              label: const Text('My Trips'),
            ),
          ],
        ),
      ),
    );
  }
}