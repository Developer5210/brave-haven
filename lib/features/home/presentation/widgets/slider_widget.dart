import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/service_locator.dart';
import '../../../safety_module/presentation/bloc/service_control_cubit.dart';
import '../../../safety_module/presentation/bloc/service_control_state.dart';
import '../../../safety_module/presentation/widgets/active_recording_card.dart';
import '../../../safety_module/presentation/widgets/service_not_ready_card.dart';
import '../../../safety_module/presentation/widgets/service_ready_card.dart';
import '../../../safety_module/presentation/widgets/service_running_card.dart';

class CombinedSliderWidget extends StatelessWidget {
  const CombinedSliderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ServiceControlCubit>(
      create: (context) => sl<ServiceControlCubit>()..initialize(),
      child: const _CombinedSliderLoader(),
    );
  }
}

class _CombinedSliderLoader extends StatelessWidget {
  const _CombinedSliderLoader();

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
        // Build the combined list of cards
        final List<Widget> allCards = [];

        // Add service control card based on state
        if (serviceState is ServiceControlNotReady) {
          allCards.add(
            ServiceNotReadyCard(
              missingRequirements: serviceState.missingRequirements,
              onGoToSettings: () async {
                await context.pushNamed(
                  MyRouteNames.safetyServiceSettingsScreen,
                );
                if (context.mounted) {
                  context.read<ServiceControlCubit>().initialize();
                }
              },
            ),
          );
        } else if (serviceState is ServiceControlReady) {
          allCards.add(
            ServiceReadyCard(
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
            ),
          );
        } else if (serviceState is ServiceControlRunning) {
          allCards.add(
            ServiceRunningCard(
              profileName: serviceState.profileName,
              remainingTime: serviceState.remainingTime,
              ttlMinutes: serviceState.ttlMinutes,
              onStop: () => _showStopConfirmation(context),
            ),
          );

          // Add recording card if recording is active
          if (serviceState.recordingStatus?.active == true) {
            allCards.add(
              ActiveRecordingCardWidget(
                elapsedTime: serviceState.recordingElapsedTime ?? '0:00',
                onSave: () => _showSaveRecordingConfirmation(context),
              ),
            );
          }
        }

        if (allCards.isEmpty) {
          return const SizedBox(
            height: 250,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return _CombinedSliderView(cards: allCards);
      },
    );
  }
}

class _CombinedSliderView extends StatefulWidget {
  final List<Widget> cards;

  const _CombinedSliderView({required this.cards});

  @override
  State<_CombinedSliderView> createState() => _CombinedSliderViewState();
}

class _CombinedSliderViewState extends State<_CombinedSliderView> {
  late final PageController _pageController;
  late final ValueNotifier<int> _currentIndex;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    _currentIndex = ValueNotifier<int>(0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) _startAutoPlay();
    });

    _pageController.addListener(_updateIndex);
  }

  @override
  void didUpdateWidget(covariant _CombinedSliderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cards.length != widget.cards.length) {
      _autoPlayTimer?.cancel();
      _startAutoPlay();
    }
  }

  void _updateIndex() {
    if (!_pageController.hasClients) return;
    final int page = (_pageController.page?.round() ?? 0).clamp(
      0,
      widget.cards.length - 1,
    );
    if (_currentIndex.value != page) _currentIndex.value = page;
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    if (widget.cards.length < 2) return;
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pageController.hasClients) return;
      final int nextPage = (_currentIndex.value + 1) % widget.cards.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.removeListener(_updateIndex);
    _pageController.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: ClipRect(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.cards.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.0),
                  child: widget.cards[index],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<int>(
          valueListenable: _currentIndex,
          builder: (_, index, __) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.cards.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: widget.cards.length > 10 ? 16 : 24,
                    height: 2,
                    decoration: BoxDecoration(
                      color: i == index
                          ? MyAppColors.primary
                          : MyAppColors.lightGrey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
