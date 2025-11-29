// lib/features/wake_words/presentation/widgets/ttl_selector_widget.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class TTLSelectorWidget extends StatelessWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  final bool enabled;

  const TTLSelectorWidget({
    super.key,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  static const _allowed = [5, 10, 15, 20, 25, 30];

  @override
  Widget build(BuildContext context) {
    final slider = Slider(
      value: value.toDouble(),
      min: 5,
      max: 30,
      divisions: 5,
      label: '$value min',
      onChanged: onChanged == null
          ? null
          : (d) {
              final nearest = _allowed.reduce(
                (a, b) => (d - a).abs() < (d - b).abs() ? a : b,
              );
              onChanged!(nearest);
            },
      activeColor: MyAppColors.primary,
      inactiveColor: const Color(0xFFE5E7EB),
    );

    return CardWidget(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Service Time To Live', style: AppStyles.body()),
              ),
              if (!enabled)
                const Icon(Icons.lock, size: 16, color: Colors.black45),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: [
              const Center(
                child: Icon(
                  Icons.schedule,
                  size: 30,
                  color: MyAppColors.themeText,
                ),
              ),
              const SizedBox(width: 8),
              Text('$value minutes', style: AppStyles.body()),
            ],
          ),
          slider,
        ],
      ),
    );
  }
}
