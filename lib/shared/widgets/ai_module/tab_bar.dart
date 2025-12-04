import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class CustomSegmentedControl extends StatelessWidget {
  final String selectedValue;
  final List<String> values;
  final Function(String) onChanged;

  const CustomSegmentedControl({
    Key? key,
    required this.selectedValue,
    required this.values,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AiModuleSpacings.lg),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: _buildButtons()),
    );
  }

  List<Widget> _buildButtons() {
    List<Widget> buttons = [];

    for (int i = 0; i < values.length; i++) {
      final value = values[i];
      final isSelected = value == selectedValue;
      final nextValue = i < values.length - 1 ? values[i + 1] : null;
      final isNextSelected = nextValue != null && nextValue == selectedValue;

      buttons.add(
        Expanded(
          child: InkWell(
            onTap: () => onChanged(value),
            borderRadius: BorderRadius.circular(32),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AiModuleColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Center(
                child: Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: AiModuleTextStyles.caption.copyWith(
                    color: isSelected
                        ? Colors.white
                        : AiModuleColors.textSecondary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Add divider only if current item is NOT selected AND next item is NOT selected
      if (i < values.length - 1 && !isSelected && !isNextSelected) {
        buttons.add(
          Container(
            width: 1,
            height: 20,
            margin: const EdgeInsets.symmetric(vertical: 8),
            color: AiModuleColors.textSecondary.withOpacity(0.3),
          ),
        );
      }
    }

    return buttons;
  }
}
