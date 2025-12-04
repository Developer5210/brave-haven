import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../core/service_locator.dart';
import '../../../safety_module/presentation/bloc/service_control_cubit.dart';
import '../../../safety_module/presentation/bloc/service_control_state.dart';
import '../../../safety_module/presentation/widgets/active_recording_status_banner.dart';
import '../../../safety_module/presentation/widgets/service_card.dart';
import '../../../safety_module/presentation/widgets/service_loading_content.dart';
import '../../../safety_module/presentation/widgets/service_not_ready_content.dart';
import '../../../safety_module/presentation/widgets/service_ready_content.dart';
import '../../../safety_module/presentation/widgets/service_running_content.dart';

class ServiceHomeCardsWidget extends StatelessWidget {
  const ServiceHomeCardsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ServiceControlCubit>(
      create: (context) => sl<ServiceControlCubit>()..initialize(),
      child: const _ServiceHomeCardsLoader(),
    );
  }
}

class _ServiceHomeCardsLoader extends StatelessWidget {
  const _ServiceHomeCardsLoader();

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

  void _showStopConfirmation(BuildContext context) {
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

  void _showSaveRecordingConfirmation(BuildContext context) {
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
              _showSnackBar(context, 'Recording saved successfully!');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ServiceControlCubit, ServiceControlState>(
      listener: (context, state) {
        if (state is ServiceControlError) {
          _showSnackBar(context, state.message, error: true);
        }
      },
      builder: (context, serviceState) {
        // Check if recording is active
        final isRecording =
            serviceState is ServiceControlRunning &&
            serviceState.recordingStatus?.active == true;

        // Build service control card content
        Widget serviceCardContent;

        if (serviceState is ServiceControlNotReady) {
          serviceCardContent = ServiceNotReadyContent(
            missingRequirements: serviceState.missingRequirements,
            onGoToSettings: () async {
              await context.pushNamed(MyRouteNames.safetyServiceSettingsScreen);
              if (context.mounted) {
                context.read<ServiceControlCubit>().initialize();
              }
            },
          );
        } else if (serviceState is ServiceControlReady) {
          serviceCardContent = ServiceReadyContent(
            profiles: serviceState.profiles,
            selectedProfileId: serviceState.selectedProfileId,
            ttlMinutes: serviceState.ttlMinutes,
            onProfileChanged: (profileId) {
              context.read<ServiceControlCubit>().updateSelectedProfile(
                profileId,
              );
            },
            onTTLChanged: (minutes) {
              context.read<ServiceControlCubit>().updateTTL(minutes);
            },
            onStart: () {
              context.read<ServiceControlCubit>().startServiceAction();
            },
          );
        } else if (serviceState is ServiceControlRunning) {
          serviceCardContent = ServiceRunningContent(
            profileName: serviceState.profileName,
            remainingTime: serviceState.remainingTime,
            ttlMinutes: serviceState.ttlMinutes,
            onStop: () => _showStopConfirmation(context),
          );
        } else {
          // Loading state
          serviceCardContent = const ServiceLoadingContent();
        }

        return Column(
          children: [
            // Recording Status Banner (shown above card when recording)
            if (isRecording)
              ActiveRecordingStatusBanner(
                elapsedTime:
                    (serviceState as ServiceControlRunning)
                        .recordingElapsedTime ??
                    '0:00',
                onSave: () => _showSaveRecordingConfirmation(context),
              ),

            // Service Card with content
            ServiceCard(child: serviceCardContent),
          ],
        );
      },
    );
  }
}
