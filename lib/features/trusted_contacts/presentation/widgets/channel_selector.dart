import 'package:app/app/themes/app_colors.dart';
import 'package:app/app/themes/app_spacings.dart';
import 'package:app/app/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class SelectionTile {
  final String title;
  final String subtitle;
  final IconData icon;

  SelectionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class CustomSelectionTiles extends StatefulWidget {
  final String title;
  final List<SelectionTile> options;
  final ValueChanged<int> onChanged;
  final int initialSelected;

  const CustomSelectionTiles({
    Key? key,
    required this.title,
    required this.options,
    required this.onChanged,
    this.initialSelected = 0,
  }) : super(key: key);

  @override
  State<CustomSelectionTiles> createState() => _CustomSelectionTilesState();
}

class _CustomSelectionTilesState extends State<CustomSelectionTiles> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSelected;
  }

  void _handleSelection(int index) {
    setState(() {
      _selectedIndex = index;
    });
    widget.onChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = AppColors.purpleIconBg;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 5),
          child: Row(
            children: [
              Text(widget.title, style: AppTextStyles.label),
              SizedBox(width: AppSpacings.xxs),
              Text(
                '*',
                style: AppTextStyles.label.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...List.generate(widget.options.length, (index) {
          final option = widget.options[index];
          final isSelected = _selectedIndex == index;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => _handleSelection(index),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isSelected ? selectedColor : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    // Icon Container
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? selectedColor
                            : selectedColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        option.icon,
                        color: isSelected ? Colors.white : selectedColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Text Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.title,
                            style: AppTextStyles.h4.copyWith(
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          SizedBox(height: AppSpacings.xxs),
                          Text(option.subtitle, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Radio Button
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? selectedColor
                              : Colors.grey.shade400,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selectedColor,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
