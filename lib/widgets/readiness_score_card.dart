import 'package:flutter/material.dart';

// Custom component: shows how ready a trip is, as an animated ring
// with three progress bars underneath.
class ReadinessScoreCard extends StatelessWidget {
  final double score; // 0 to 100
  final double packing; // 0 to 1
  final double itinerary; // 0 to 1
  final double budget; // 0 to 1

  const ReadinessScoreCard({
    super.key,
    required this.score,
    required this.packing,
    required this.itinerary,
    required this.budget,
  });

  Color get _color {
    if (score >= 70) return Colors.green;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  String get _label {
    if (score >= 70) return 'Ready to go';
    if (score >= 40) return 'Getting there';
    return 'Needs work';
  }

  Widget _bar(String label, double value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.teal),
          const SizedBox(width: 8),
          SizedBox(width: 75, child: Text(label)),
          Expanded(
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: Colors.teal,
              backgroundColor: Colors.grey.shade300,
            ),
          ),
          const SizedBox(width: 8),
          Text('${(value * 100).round()}%'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Trip Readiness',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: score / 100),
              duration: const Duration(milliseconds: 900),
              builder: (context, value, _) {
                return SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 12,
                          color: _color,
                          backgroundColor: Colors.grey.shade300,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(value * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _label,
                            style: TextStyle(
                              color: _color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _bar('Packing', packing, Icons.luggage),
            _bar('Itinerary', itinerary, Icons.map),
            _bar('Budget', budget, Icons.payments),
          ],
        ),
      ),
    );
  }
}