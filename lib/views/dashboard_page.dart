import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TrailMate Lanka')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hiking, size: 80, color: Colors.teal),
            SizedBox(height: 16),
            Text('Plan your trip', style: TextStyle(fontSize: 22)),
          ],
        ),
      ),
    );
  }
}