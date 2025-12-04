import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class ErrorProfilesState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const ErrorProfilesState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRetry,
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AiModuleSpacings.xl),
                        decoration: BoxDecoration(
                          color: AiModuleColors.errorLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.error_outline_rounded,
                          size: 64,
                          color: AiModuleColors.error,
                        ),
                      ),
                      const SizedBox(height: AiModuleSpacings.xl),
                      Text(
                        'Unable to Load Profiles',
                        style: AiModuleTextStyles.h3,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AiModuleSpacings.sm),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AiModuleTextStyles.bodyMedium.copyWith(
                          color: AiModuleColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AiModuleSpacings.xxl),
                      OutlinedButton.icon(
                        onPressed: () => onRetry(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AiModuleColors.primary,
                          side: BorderSide(
                            color: AiModuleColors.primary,
                            width: 2,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AiModuleSpacings.xl,
                            vertical: AiModuleSpacings.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
