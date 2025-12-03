// lib/features/ai_module/presentation/widgets/analytics_reflection_card.dart

import 'package:flutter/material.dart';

class AnalyticsReflectionCard extends StatelessWidget {
  final String reflection;

  const AnalyticsReflectionCard({Key? key, required this.reflection})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Colors.purple[50],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.purple[300]!, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'A Gentle Thought',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Reflection text
            Text(
              reflection,
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                fontStyle: FontStyle.italic,
                color: Colors.purple[900],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
