import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../core/native_permission_service.dart';
import '../../../../shared/widgets/app_bar_old.dart';
import '../../../../shared/widgets/app_location_disclosure_dialog.dart';
import '../bloc/safety_service_settings_cubit.dart';
import '../bloc/safety_service_settings_state.dart';
import '../widgets/interest_profiles_status_card.dart';
import '../widgets/permissions_status_card.dart';
import '../widgets/safety_words_status_card.dart';
import '../widgets/trusted_contacts_status_card.dart';
import '../widgets/user_profile_status_card.dart';

class SafetyServiceSettingsScreen extends StatelessWidget {
  const SafetyServiceSettingsScreen({super.key});

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.black87,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleNavigation(
    BuildContext context,
    Future<void> Function() navigationAction,
  ) async {
    await navigationAction();
    if (context.mounted) {
      context.read<SafetyServiceSettingsCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Safety Service Settings'),
      body: BlocConsumer<SafetyServiceSettingsCubit, SafetyServiceSettingsState>(
        listener: (context, state) {
          if (state is SafetyServiceSettingsError) {
            _showSnackBar(context, state.message, error: true);
          }
        },
        builder: (context, state) {
          if (state is SafetyServiceSettingsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is SafetyServiceSettingsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppStyles.body2()),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<SafetyServiceSettingsCubit>().initialize();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is! SafetyServiceSettingsLoaded) {
            return const SizedBox();
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<SafetyServiceSettingsCubit>().refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Permissions Card
                PermissionsStatusCard(
                  hasMicrophonePermission: state.hasMicrophonePermission,
                  hasLocationPermission: state.hasLocationPermission,
                  hasBackgroundLocationPermission:
                      state.hasBackgroundLocationPermission,
                  onRequestPermissions: () async {
                    final hasInUse =
                        await PermissionService.checkLocationWhenInUsePermission();
                    final hasAlways =
                        await PermissionService.checkLocationAlwaysPermission();

                    if (!hasInUse || !hasAlways) {
                      if (context.mounted) {
                        final agreed = await showDialog<bool>(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) =>
                              const AppLocationDisclosureDialog(),
                        );
                        if (agreed != true) {
                          return; // Halt if the user selects 'No Thanks'
                        }
                      }
                    }

                    if (context.mounted) {
                      await context
                          .read<SafetyServiceSettingsCubit>()
                          .requestAllPermissions();
                    }
                  },
                  onOpenSettings: () async {
                    await PermissionService.openAppSettings();
                    if (context.mounted) {
                      context.read<SafetyServiceSettingsCubit>().refresh();
                    }
                  },
                ),

                const SizedBox(height: 16),

                // 2. User Profile Status Card
                UserProfileStatusCard(
                  isComplete: state.userProfileComplete,
                  userName: state.userName,
                  userEmail: state.userEmail,
                  userPhone: state.userPhone,
                  onTapEdit: () => _handleNavigation(
                    context,
                    () => context.pushNamed(MyRouteNames.myProfile),
                  ),
                ),

                const SizedBox(height: 16),

                // 3. Safety Words Card
                SafetyWordsStatusCard(
                  count: state.safetyWordsCount,
                  onTap: () => _handleNavigation(
                    context,
                    () => context.pushNamed(MyRouteNames.safetyWordManager),
                  ),
                ),

                const SizedBox(height: 16),

                // 4. Trusted Contacts Card
                TrustedContactsStatusCard(
                  shareableCount: state.shareableContactsCount,
                  onTap: () =>
                      context.goNamed(MyRouteNames.homeTrustedContacts),
                ),

                const SizedBox(height: 16),

                // 5. Partner Profiles Card
                InterestProfilesStatusCard(
                  count: state.interestProfilesCount,
                  onTap: () =>
                      context.goNamed(MyRouteNames.homeInterestProfiles),
                ),

                const SizedBox(height: 24),

                // Info message
                _buildInfoMessage(state.allRequirementsMet),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoMessage(bool allRequirementsMet) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: allRequirementsMet
            ? MyAppColors.green.withValues(alpha: 0.1)
            : MyAppColors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: allRequirementsMet
              ? MyAppColors.green.withValues(alpha: 0.3)
              : MyAppColors.red.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            allRequirementsMet ? Icons.check_circle : Icons.info_outline,
            color: allRequirementsMet ? MyAppColors.green : MyAppColors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              allRequirementsMet
                  ? 'All requirements met! You can now start the service.'
                  : 'Complete all requirements above to enable the service.',
              style: AppStyles.body4(
                color: allRequirementsMet ? MyAppColors.green : MyAppColors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
