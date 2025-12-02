// lib/features/ai_module/presentation/widgets/analytics_flags_card.dart

import 'package:flutter/material.dart';

class AnalyticsFlagsCard extends StatelessWidget {
  final String concerningMoments;
  final String positiveMoments;

  const AnalyticsFlagsCard({
    Key? key,
    required this.concerningMoments,
    required this.positiveMoments,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasConcerning = concerningMoments.isNotEmpty;
    final hasPositive = positiveMoments.isNotEmpty;

    if (!hasConcerning && !hasPositive) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Concerning moments
        if (hasConcerning)
          Card(
            elevation: 2,
            color: Colors.red[50],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.red[200]!, width: 1.5),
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
                          color: Colors.red[100],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.flag,
                          color: Colors.red,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Concerning Moments',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    concerningMoments,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.red[900],
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (hasConcerning && hasPositive) const SizedBox(height: 16),

        // Positive moments
        if (hasPositive)
          Card(
            elevation: 2,
            color: Colors.green[50],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.green[200]!, width: 1.5),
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
                          color: Colors.green[100],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified,
                          color: Colors.green,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Positive Moments',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    positiveMoments,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.green[900],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
