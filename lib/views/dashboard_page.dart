import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/dashboard_controller.dart';
import '../widgets/readiness_score_card.dart';
import 'trip_detail_page.dart';
import 'trip_list_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardController()..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  Future<void> _go(BuildContext context, Widget page) async {
    final controller = context.read<DashboardController>();
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    controller.load(); // refresh the score when coming back
  }

  Widget _header(int tripCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.hiking, size: 56, color: Colors.white),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Plan. Pack. Go.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$tripCount trip(s) planned',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final data = controller.next;

    return Scaffold(
      appBar: AppBar(title: const Text('TrailMate Lanka')),
      body: controller.isLoading && data == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _header(controller.tripCount),
                const SizedBox(height: 16),
                if (data == null)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Add your first trip to see your readiness score.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else ...[
                  Text(
                    'Next trip: ${data.trip.title} (${data.trip.destination})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ReadinessScoreCard(
                    score: data.score,
                    packing: data.packing,
                    itinerary: data.itinerary,
                    budget: data.budget,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _go(context, TripDetailPage(trip: data.trip)),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Open this trip'),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _go(context, const TripListPage()),
                  icon: const Icon(Icons.list),
                  label: const Text('My Trips'),
                ),
              ],
            ),
    );
  }
}