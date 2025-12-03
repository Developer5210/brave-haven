// lib/features/ai_module/presentation/screens/profile_hub_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/routes/route_names.dart';
import '../../../../../core/service_locator.dart';
import '../../bloc/ai_chat_cubit.dart';
import '../../bloc/ai_chat_state.dart';
import '../../bloc/safety_record_cubit.dart';
import 'ai_chat_tab.dart';
import 'safety_record_rab.dart';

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
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Load AI messages
    context.read<AiChatCubit>().loadMessages(widget.interestProfileId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.profileName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            BlocBuilder<AiChatCubit, AiChatState>(
              builder: (context, state) {
                if (state is AiChatLoaded && state.messages.isNotEmpty) {
                  return Text(
                    '${state.messages.length} journal ${state.messages.length == 1 ? 'entry' : 'entries'}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  );
                }
                return const Text(
                  'Start your journey',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w300),
                );
              },
            ),
          ],
        ),
        actions: [
          // Show analytics button only on AI Journal tab
          ListenableBuilder(
            listenable: _tabController,
            builder: (context, _) {
              if (_tabController.index == 0) {
                return IconButton(
                  icon: const Icon(Icons.analytics_outlined),
                  onPressed: () {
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
                  tooltip: 'View Analytics',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.chat_bubble_outline, size: 20),
              text: 'AI Journal',
            ),
            Tab(icon: Icon(Icons.security, size: 20), text: 'Safety Records'),
          ],
        ),
      ),
      body: BlocProvider(
        create: (context) =>
            sl<EvidenceAndSosHistoryCubit>()
              ..initializeForProfile(widget.interestProfileId),
        child: TabBarView(
          controller: _tabController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Tab 1: AI Journal
            AiJournalTab(
              interestProfileId: widget.interestProfileId,
              profileName: widget.profileName,
              redFlags: widget.redFlags,
              greenFlags: widget.greenFlags,
            ),

            // Tab 2: Safety Records
            SafetyRecordsTab(
              interestProfileId: widget.interestProfileId,
              profileName: widget.profileName,
            ),
          ],
        ),
      ),
    );
  }
}
