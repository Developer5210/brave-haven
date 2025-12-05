// lib/features/ai_module/presentation/screens/partner_detail/partner_detail_screen.dart
// OPTIMIZED VERSION - Fixes hanging/delay issues

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/routes/route_names.dart';
import '../../../../../app/themes/app_colors.dart';
import '../../../../../core/service_locator.dart';
import '../../../../../shared/widgets/app_bar.dart';
import '../../../../../shared/widgets/app_buttons.dart';
import '../../../../../shared/widgets/app_tab_bar.dart';
import '../../bloc/ai_chat_cubit.dart';
import '../../bloc/safety_record_cubit.dart';
import 'ai_chat_tab.dart';
import 'safety_record_tab.dart';

class ProfileHubScreen extends StatefulWidget {
  final String interestProfileId;
  final String profileName;
  final List<String> redFlags;
  final List<String> greenFlags;

  const ProfileHubScreen({
    Key? key,
    required this.interestProfileId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
  }) : super(key: key);

  @override
  State<ProfileHubScreen> createState() => _ProfileHubScreenState();
}

class _ProfileHubScreenState extends State<ProfileHubScreen>
    with SingleTickerProviderStateMixin {
  final _tabValues = ['Chat', 'Safety History'];
  int _selectedTab = 0;

  // Track initialized tabs
  final Set<int> _initializedTabs = {0}; // Chat initialized by default

  // Lazy-loaded cubits
  late final AiChatCubit _chatCubit;
  EvidenceAndSosHistoryCubit? _safetyCubit;

  // Page controller
  late final PageController _pageController;
  bool _isAnimating = false;

  // Loading state
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _initializeScreen();
  }

  /// Initialize screen asynchronously to prevent blocking
  Future<void> _initializeScreen() async {
    // Create chat cubit (heavy operation)
    _chatCubit = sl<AiChatCubit>();

    // Give UI a chance to render
    await Future.delayed(const Duration(milliseconds: 50));

    if (!mounted) return;

    // Load messages in background
    _chatCubit.loadMessages(widget.interestProfileId);

    // Mark initialization complete
    if (mounted) {
      setState(() => _isInitializing = false);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _chatCubit.close();
    _safetyCubit?.close();
    super.dispose();
  }

  void _onTabChanged(String value) {
    if (_isAnimating) return;

    final newIndex = _tabValues.indexOf(value);

    setState(() {
      _selectedTab = newIndex;
      _isAnimating = true;
    });

    _pageController
        .animateToPage(
          newIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        )
        .then((_) {
          if (mounted) {
            setState(() => _isAnimating = false);
          }
        });

    // Lazy initialize Safety Records
    if (newIndex == 1 && !_initializedTabs.contains(1)) {
      _initializedTabs.add(1);

      // Create cubit if needed
      _safetyCubit ??= sl<EvidenceAndSosHistoryCubit>();

      // Initialize after animation completes
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted && _safetyCubit != null) {
          _safetyCubit!.initializeForProfile(widget.interestProfileId);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBars.simple(
        context,
        title: widget.profileName,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AppButtons.icon(
              isCircle: false,
              icon: Icons.auto_graph_rounded,
              onPressed: _isInitializing
                  ? () {} // Disable during initialization
                  : () {
                      context.pushNamed(
                        MyRouteNames.aiAnalytics,
                        extra: {
                          'interestProfileId': widget.interestProfileId,
                          'profileName': widget.profileName,
                          'redFlags': widget.redFlags,
                          'greenFlags': widget.greenFlags,
                        },
                      );
                    },
            ),
          ),
        ],
      ),
      // appBar: _buildAppBar(),
      body: _isInitializing ? _buildInitializingState() : _buildContent(),
    );
  }

  Widget _buildInitializingState() {
    return Column(
      children: [
        // Show tabs immediately for smooth UX
        AppTabBar(
          selectedValue: _tabValues[_selectedTab],
          values: _tabValues,
          onChanged: (_) {}, // Disabled during init
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading ${widget.profileName}...',
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTabBar(
          selectedValue: _tabValues[_selectedTab],
          values: _tabValues,
          onChanged: _onTabChanged,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            padding: EdgeInsets.only(top: 1.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  BlocProvider.value(
                    value: _chatCubit,
                    child: AiJournalTab(
                      interestProfileId: widget.interestProfileId,
                      profileName: widget.profileName,
                      redFlags: widget.redFlags,
                      greenFlags: widget.greenFlags,
                    ),
                  ),

                  // Safety Records Tab
                  _buildSafetyTab(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyTab() {
    // Create cubit only when needed
    _safetyCubit ??= sl<EvidenceAndSosHistoryCubit>();

    return BlocProvider.value(
      value: _safetyCubit!,
      child: SafetyRecordsTab(
        interestProfileId: widget.interestProfileId,
        profileName: widget.profileName,
        isInitialized: _initializedTabs.contains(1),
      ),
    );
  }
}
