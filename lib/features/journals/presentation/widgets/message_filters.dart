import 'package:app/app/themes/app_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/shared/widgets/card_widget.dart';
import 'package:flutter/material.dart';

enum MessageFilter { all, positive, negative }

class MessageFilters extends StatelessWidget {
  final MessageFilter selectedFilter;
  final ValueChanged<MessageFilter> onFilterChanged;

  const MessageFilters({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10),
      child: CardWidget(
        padding: 10,
        child: Row(
          children: [
            _FilterTab(
              title: 'All Flags',
              filter: MessageFilter.all,
              isActive: selectedFilter == MessageFilter.all,
              activeColor: MyAppColors.primary,
              onTap: () => onFilterChanged(MessageFilter.all),
            ),
            _FilterTab(
              title: 'Green Flags',
              filter: MessageFilter.positive,
              isActive: selectedFilter == MessageFilter.positive,
              activeColor: MyAppColors.green,
              onTap: () => onFilterChanged(MessageFilter.positive),
            ),
            _FilterTab(
              title: 'Red Flags',
              filter: MessageFilter.negative,
              isActive: selectedFilter == MessageFilter.negative,
              activeColor: MyAppColors.red,
              onTap: () => onFilterChanged(MessageFilter.negative),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String title;
  final MessageFilter filter;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterTab({
    required this.title,
    required this.filter,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppStyles.body2(
              color: isActive ? Colors.white : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}
