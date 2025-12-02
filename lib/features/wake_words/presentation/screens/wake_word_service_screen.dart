import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../cubits/wake_word_service/wake_word_service_cubit.dart';
import '../cubits/wake_word_service/wake_word_service_state.dart';
import '../widgets/permission_status_widget.dart';
import '../widgets/profile_picker_widget.dart';
import '../widgets/service_status_card.dart';
import '../widgets/trusted_contacts_info.dart';
import '../widgets/ttl_selector_widget.dart';
import '../widgets/user_status_widget.dart'; // 🆕 Import

class WakeWordServiceScreen extends StatefulWidget {
  const WakeWordServiceScreen({super.key});

  @override
  State<WakeWordServiceScreen> createState() => _WakeWordServiceScreenState();
}

class _WakeWordServiceScreenState extends State<WakeWordServiceScreen>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reloadOnResume();
    }
  }

  Future<void> _reloadOnResume() async {
    final cubit = context.read<WakeWordServiceCubit>();
    final currentState = cubit.state;

    if (currentState is WakeWordServiceLoaded) {
      // The cubit will handle this internally via polling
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

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: AppBarWidget(title: 'Wake Word Service'),
      body: BlocConsumer<WakeWordServiceCubit, WakeWordServiceState>(
        listener: (context, state) {
          if (state is WakeWordServiceError) {
            _showSnackBar(state.message, error: true);
          }
        },
        builder: (context, state) {
          if (state is WakeWordServiceLoading) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is! WakeWordServiceLoaded) {
            return const SizedBox();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await context.read<WakeWordServiceCubit>().initialize();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Service Status Card
                if (state.isRunning)
                  ServiceStatusCard(
                    isRunning: state.isRunning,
                    profileName: state.serviceStatus?.profileName ?? '',
                    remainingTime: state.remainingTime,
                  ),

                if (state.isRunning) const SizedBox(height: 16),

                // 🆕 User Status Section
                UserStatusWidget(user: state.user),

                const SizedBox(height: 16),

                // Permissions Section
                CardWidget(
                  padding: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Permissions', style: AppStyles.body()),
                          ),
                          if (!state.isRunning)
                            TextButton(
                              onPressed: () {
                                context
                                    .read<WakeWordServiceCubit>()
                                    .requestPermissions();
                              },
                              child: const Text('Grant All'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PermissionStatusWidget(
                        label: 'Microphone',
                        granted: state.hasMicrophonePermission,
                      ),
                      const SizedBox(height: 8),
                      PermissionStatusWidget(
                        label: 'Location',
                        granted: state.hasLocationPermission,
                      ),
                      const SizedBox(height: 8),
                      PermissionStatusWidget(
                        label: 'Background Location',
                        granted: state.hasBackgroundLocationPermission,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Trusted Contacts Info
                TrustedContactsInfo(
                  count: state.trustedContactsCount,
                  shareableCount: state.shareableContactsCount,
                  onTapRefresh: () {
                    context.read<WakeWordServiceCubit>().initialize();
                  },
                ),

                const SizedBox(height: 16),

                // Profile Picker
                ProfilePickerWidget(
                  profiles: state.profiles,
                  selectedId: state.selectedProfileId,
                  onChanged: state.isRunning
                      ? null
                      : (profileId) {
                          context
                              .read<WakeWordServiceCubit>()
                              .updateSelectedProfile(profileId);
                        },
                  loading: false,
                  enabled: !state.isRunning,
                ),

                const SizedBox(height: 16),

                // TTL Selector
                TTLSelectorWidget(
                  value: state.ttlMinutes,
                  onChanged: state.isRunning
                      ? null
                      : (minutes) {
                          context.read<WakeWordServiceCubit>().updateTTL(
                            minutes,
                          );
                        },
                  enabled: !state.isRunning,
                ),

                const SizedBox(height: 24),

                // Info text about per-contact SOS messages
                if (!state.isRunning)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MyAppColors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MyAppColors.blue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: MyAppColors.blue,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Each shareable contact will receive their own personalized SOS message',
                            style: AppStyles.body4(color: MyAppColors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // Start/Stop Button
                MyButtons.basic(
                  height: 55,
                  onPressed: () {
                    context.read<WakeWordServiceCubit>().toggleService();
                  },
                  title: state.isRunning ? 'Stop Service' : 'Start Service',
                  color: state.isRunning
                      ? MyAppColors.red
                      : MyAppColors.primary,
                ),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
