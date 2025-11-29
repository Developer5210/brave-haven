import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/native_permission_service.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/gradient_icon.dart';
import '../../../../shared/widgets/spaces.dart';
import '../cubits/wake_word_manager/wake_word_manager_cubit.dart';
import '../cubits/wake_word_manager/wake_word_manager_state.dart';
import '../widgets/mic_button.dart';
import '../widgets/permission_prompt.dart';
import '../widgets/wake_word_list.dart';

class WakeWordManagerScreen extends StatefulWidget {
  const WakeWordManagerScreen({super.key});

  @override
  State<WakeWordManagerScreen> createState() => _WakeWordManagerScreenState();
}

class _WakeWordManagerScreenState extends State<WakeWordManagerScreen>
    with WidgetsBindingObserver {
  bool _checkingPerms = true;
  bool _hasMic = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkMic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkMic();
    }
  }

  Future<void> _checkMic() async {
    setState(() => _checkingPerms = true);

    try {
      final hasMic = await PermissionService.checkMicrophonePermission();
      final hasSpeech = await PermissionService.checkSpeechPermission();

      debugPrint('Microphone Permission: $hasMic');
      debugPrint('Speech Permission: $hasSpeech');

      if (!mounted) return;

      setState(() {
        _hasMic = hasMic && hasSpeech;
        _checkingPerms = false;
      });
    } catch (e) {
      debugPrint('Error checking microphone permission: $e');
      if (!mounted) return;
      setState(() {
        _hasMic = false;
        _checkingPerms = false;
      });
    }
  }

  Future<void> _requestMic() async {
    setState(() => _checkingPerms = true);

    try {
      final micGranted = await PermissionService.requestMicrophonePermission();
      final speechGranted = await PermissionService.requestSpeechPermission();

      debugPrint('Mic Granted: $micGranted');
      debugPrint('Speech Granted: $speechGranted');

      if (!mounted) return;

      final isGranted = micGranted && speechGranted;

      setState(() {
        _hasMic = isGranted;
        _checkingPerms = false;
      });

      if (!isGranted) {
        _showSnackBar(
          'Microphone and speech permissions are required',
          error: true,
        );
        _showSettingsDialog();
      } else {
        _showSnackBar('Permissions granted!');
      }
    } catch (e) {
      debugPrint('Error requesting microphone permission: $e');
      if (!mounted) return;

      setState(() {
        _hasMic = false;
        _checkingPerms = false;
      });

      _showSnackBar('Error requesting permission: $e', error: true);
    }
  }

  Future<void> _showSettingsDialog() async {
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Denied'),
        content: const Text(
          'Microphone access was denied. To use wake word recording, please enable microphone permission in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );

    if (shouldOpen == true) {
      await PermissionService.openAppSettings();
    }
  }

  void _showSnackBar(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? Colors.red : Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showHome = _hasMic && !_checkingPerms;

    return Scaffold(
      appBar: AppBarWidget(title: 'Wake Words'),
      body: Center(
        child: _checkingPerms
            ? const CircularProgressIndicator(color: MyAppColors.primary)
            : (showHome ? _homeBody() : _permissionBody()),
      ),
      floatingActionButton: showHome
          ? GradientIconButton(
              onTap: () async {
                await context.pushNamed(MyRouteNames.wakeWordRecorder);
                if (mounted) {
                  context.read<WakeWordManagerCubit>().refreshWakeWords();
                }
              },
            )
          : null,
    );
  }

  Widget _permissionBody() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        SpaceH40(),
        MicButton(),
        SpaceH40(),
        Text('Wake Word Recording', style: AppStyles.subHeading()),
        SpaceH10(),
        Text(
          'Grant microphone permission to record wake words.',
          textAlign: TextAlign.center,
          style: AppStyles.body2(),
        ),
        Spacer(),
        PermissionPromptWidget(onRequestPermission: _requestMic),
      ],
    ),
  );

  Widget _homeBody() {
    return BlocBuilder<WakeWordManagerCubit, WakeWordManagerState>(
      builder: (context, state) {
        if (state is WakeWordManagerLoading) {
          return const Center(
            child: CircularProgressIndicator(color: MyAppColors.primary),
          );
        }

        if (state is WakeWordManagerError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: AppStyles.body2(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<WakeWordManagerCubit>().loadWakeWords();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is WakeWordManagerLoaded) {
          if (state.wakeWords.isEmpty) {
            return _emptyList();
          }

          return WakeWordList(
            wakeWords: state.wakeWords,
            playingWakeWordId: state.playingWakeWordId,
            downloadingWakeWordId: state.downloadingWakeWordId,
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget _emptyList() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.mic_off, size: 64, color: Colors.black45),
          const SizedBox(height: 8),
          Text('No wake words yet', style: AppStyles.body()),
          const SizedBox(height: 8),
          Text(
            'Tap the mic button to add your first wake word',
            style: AppStyles.body3(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
