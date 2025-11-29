// widgets/filter_popup_menu.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';

class FilterPopupMenu extends StatelessWidget {
  final AnalyticsFilter currentFilter;
  final VoidCallback onClose;
  final AnalyticsCubit cubit;

  const FilterPopupMenu({
    super.key,
    required this.currentFilter,
    required this.onClose,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AnalyticsColors.primaryPurple, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Close
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Time Period',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AnalyticsColors.textPrimary,
                    ),
                  ),
                  InkWell(
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 18,
                        color: AnalyticsColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: AnalyticsColors.chartGrid,
            ),

            // Menu Items
            _buildItem(
              context,
              title: 'Overall',
              value: AnalyticsFilter.overall,
              isSelected: currentFilter == AnalyticsFilter.overall,
            ),
            _buildItem(
              context,
              title: 'Last Week',
              value: AnalyticsFilter.lastWeek,
              isSelected: currentFilter == AnalyticsFilter.lastWeek,
            ),
            _buildItem(
              context,
              title: 'Last Month',
              value: AnalyticsFilter.lastMonth,
              isSelected: currentFilter == AnalyticsFilter.lastMonth,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required String title,
    required AnalyticsFilter value,
    required bool isSelected,
  }) {
    return BlocProvider.value(
      value: cubit,
      child: BlocBuilder<AnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          return InkWell(
            onTap: () {
              context.read<AnalyticsCubit>().changeFilter(value);
              onClose();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected
                    ? AnalyticsColors.primaryPurple.withValues(alpha: 0.1)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (isSelected)
                    Icon(
                      Icons.check,
                      size: 16,
                      color: AnalyticsColors.primaryPurple,
                    ),
                  if (isSelected) const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected
                          ? AnalyticsColors.primaryPurple
                          : AnalyticsColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
