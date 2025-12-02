// lib/features/safety_module/presentation/screens/service_control_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/button.dart';
import '../bloc/service_control_cubit.dart';
import '../bloc/service_control_state.dart';
import '../widgets/active_recording_card.dart';
import '../widgets/service_control_card.dart';
import '../widgets/service_readiness_card.dart';
import '../widgets/service_running_card.dart';

class ServiceControlScreen extends StatefulWidget {
  const ServiceControlScreen({super.key});

  @override
  State<ServiceControlScreen> createState() => _ServiceControlScreenState();
}

class _ServiceControlScreenState extends State<ServiceControlScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<ServiceControlCubit>().initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ServiceControlCubit>().initialize();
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
    return Scaffold(
      appBar: AppBarWidget(title: 'Service Control'),
      body: BlocConsumer<ServiceControlCubit, ServiceControlState>(
        listener: (context, state) {
          if (state is ServiceControlError) {
            _showSnackBar(state.message, error: true);
          }
        },
        builder: (context, state) {
          if (state is ServiceControlLoading) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is ServiceControlError) {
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
                      context.read<ServiceControlCubit>().initialize();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ServiceControlNotReady) {
            return RefreshIndicator(
              onRefresh: () => context.read<ServiceControlCubit>().initialize(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ServiceReadinessCard(
                    missingRequirements: state.missingRequirements,
                    onGoToSettings: () async {
                      // await context.pushNamed(
                      //   MyRouteNames.safetyServiceSettings,
                      // );
                      // if (mounted) {
                      //   context.read<ServiceControlCubit>().initialize();
                      // }
                    },
                  ),
                ],
              ),
            );
          }

          if (state is ServiceControlReady) {
            return RefreshIndicator(
              onRefresh: () => context.read<ServiceControlCubit>().initialize(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ServiceControlCard(
                    profiles: state.profiles,
                    selectedProfileId: state.selectedProfileId,
                    ttlMinutes: state.ttlMinutes,
                    onProfileChanged: (profileId) {
                      context.read<ServiceControlCubit>().updateSelectedProfile(
                        profileId,
                      );
                    },
                    onTTLChanged: (minutes) {
                      context.read<ServiceControlCubit>().updateTTL(minutes);
                    },
                  ),
                  const SizedBox(height: 24),
                  MyButtons.basic(
                    height: 55,
                    onPressed: () {
                      context.read<ServiceControlCubit>().startServiceAction();
                    },
                    title: 'Start Service',
                    color: MyAppColors.primary,
                  ),
                ],
              ),
            );
          }

          if (state is ServiceControlRunning) {
            return RefreshIndicator(
              onRefresh: () => context.read<ServiceControlCubit>().initialize(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ServiceRunningCard(
                    profileName: state.profileName,
                    remainingTime: state.remainingTime,
                    ttlMinutes: state.ttlMinutes,
                  ),

                  // ⭐ ADDED: Active Recording Card
                  if (state.recordingStatus?.active == true) ...[
                    const SizedBox(height: 16),
                    ActiveRecordingCard(
                      recordingStatus: state.recordingStatus!,
                      elapsedTime: state.recordingElapsedTime ?? '0:00',
                      onSave: () {
                        _showSaveRecordingConfirmation();
                      },
                    ),
                  ],

                  const SizedBox(height: 24),
                  MyButtons.basic(
                    height: 55,
                    onPressed: () {
                      _showStopConfirmation();
                    },
                    title: 'Stop Service',
                    color: MyAppColors.red,
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  void _showStopConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Stop Service?'),
        content: const Text(
          'Are you sure you want to stop the wake word service?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ServiceControlCubit>().stopServiceAction();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
  }

  // ⭐ ADDED: Save recording confirmation
  void _showSaveRecordingConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Recording?'),
        content: const Text(
          'This will stop the current recording and save it. Do you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ServiceControlCubit>().saveCurrentRecording();
              _showSnackBar('Recording saved successfully!');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
