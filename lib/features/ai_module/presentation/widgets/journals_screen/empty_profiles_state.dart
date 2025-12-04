import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class EmptyProfilesState extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const EmptyProfilesState({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AiModuleColors.primary,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AiModuleSpacings.xxxl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AiModuleSpacings.xxl),
                        decoration: BoxDecoration(
                          color: AiModuleColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_outline_rounded,
                          size: 64,
                          color: AiModuleColors.primary,
                        ),
                      ),
                      const SizedBox(height: AiModuleSpacings.xl),
                      Text(
                        'No Interest Profiles Yet',
                        style: AiModuleTextStyles.h3,
                      ),
                      const SizedBox(height: AiModuleSpacings.sm),
                      Text(
                        'Create profiles to start journaling',
                        style: AiModuleTextStyles.bodyMedium.copyWith(
                          color: AiModuleColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
