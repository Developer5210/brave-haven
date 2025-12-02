// lib/features/safety_module/presentation/screens/safety_service_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../bloc/safety_service_settings_cubit.dart';
import '../bloc/safety_service_settings_state.dart';
import '../widgets/interest_profiles_status_card.dart';
import '../widgets/permissions_status_card.dart';
import '../widgets/trusted_contacts_status_card.dart';
import '../widgets/user_profile_status_card.dart';
import '../widgets/wake_word_recording_bottom_sheet.dart';
import '../widgets/wake_words_status_card.dart';

class SafetyServiceSettingsScreen extends StatefulWidget {
  const SafetyServiceSettingsScreen({super.key});

  @override
  State<SafetyServiceSettingsScreen> createState() =>
      _SafetyServiceSettingsScreenState();
}

class _SafetyServiceSettingsScreenState
    extends State<SafetyServiceSettingsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<SafetyServiceSettingsCubit>().initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<SafetyServiceSettingsCubit>().refresh();
    }
  }

  void _showSnackBar(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.black87,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showWakeWordBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const WakeWordRecordingBottomSheet(),
    ).then((_) {
      // Refresh when bottom sheet closes
      context.read<SafetyServiceSettingsCubit>().refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Safety Service Settings'),
      body: BlocConsumer<SafetyServiceSettingsCubit, SafetyServiceSettingsState>(
        listener: (context, state) {
          if (state is SafetyServiceSettingsError) {
            _showSnackBar(state.message, error: true);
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
                // 1. User Profile Status Card
                UserProfileStatusCard(
                  isComplete: state.userProfileComplete,
                  userName: state.userName,
                  userEmail: state.userEmail,
                  userPhone: state.userPhone,
                  onTapEdit: () async {
                    // Navigate to user profile screen
                    // await context.pushNamed(MyRouteNames.profile);
                    // if (mounted) {
                    //   context.read<SafetyServiceSettingsCubit>().refresh();
                    // }
                  },
                ),

                const SizedBox(height: 16),

                // 2. Permissions Card
                PermissionsStatusCard(
                  hasMicrophonePermission: state.hasMicrophonePermission,
                  hasLocationPermission: state.hasLocationPermission,
                  hasBackgroundLocationPermission:
                      state.hasBackgroundLocationPermission,
                  onRequestPermissions: () async {
                    await context
                        .read<SafetyServiceSettingsCubit>()
                        .requestAllPermissions();
                  },
                ),

                const SizedBox(height: 16),

                // 3. Wake Words Card
                WakeWordsStatusCard(
                  count: state.wakeWordsCount,
                  onTap: _showWakeWordBottomSheet,
                ),

                const SizedBox(height: 16),

                // 4. Trusted Contacts Card
                TrustedContactsStatusCard(
                  shareableCount: state.shareableContactsCount,
                  onTap: () async {
                    // Navigate to trusted contacts screen
                    // await context.pushNamed(MyRouteNames.trustedContacts);
                    // if (mounted) {
                    //   context.read<SafetyServiceSettingsCubit>().refresh();
                    // }
                  },
                ),

                const SizedBox(height: 16),

                // 5. Interest Profiles Card
                InterestProfilesStatusCard(
                  count: state.interestProfilesCount,
                  onTap: () async {
                    // Navigate to interest profiles screen
                    // await context.pushNamed(MyRouteNames.interestProfiles);
                    // if (mounted) {
                    //   context.read<SafetyServiceSettingsCubit>().refresh();
                    // }
                  },
                ),

                const SizedBox(height: 24),

                // Info message
                if (state.allRequirementsMet)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MyAppColors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MyAppColors.green.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: MyAppColors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'All requirements met! You can now start the service.',
                            style: AppStyles.body4(color: MyAppColors.green),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MyAppColors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MyAppColors.red.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: MyAppColors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Complete all requirements above to enable the service.',
                            style: AppStyles.body4(color: MyAppColors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
