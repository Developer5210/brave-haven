import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/routes/route_names.dart';
import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../core/service_locator.dart';
import '../../../../../shared/widgets/ai_module/app_bar.dart';
import '../../../../../shared/widgets/ai_module/floating_action_button.dart';
import '../../../../../shared/widgets/ai_module/tab_bar.dart';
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

class _ProfileHubScreenState extends State<ProfileHubScreen> {
  final _tabValues = ['Chat', 'Safety History'];
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    context.read<AiChatCubit>().loadMessages(widget.interestProfileId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AiModuleColors.background,
      appBar: MyAppBars.simple(
        context,
        title: widget.profileName,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AiFloatingButton(
              icon: Icons.analytics_outlined,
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
              isSecondary: true,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomSegmentedControl(
            selectedValue: _tabValues[_selectedTab],
            values: _tabValues,
            onChanged: (v) =>
                setState(() => _selectedTab = _tabValues.indexOf(v)),
          ),

          const SizedBox(height: 12),

          // White container with content
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(top: 2.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: BlocProvider(
                create: (context) =>
                    sl<EvidenceAndSosHistoryCubit>()
                      ..initializeForProfile(widget.interestProfileId),
                child: IndexedStack(
                  index: _selectedTab,
                  children: [
                    AiJournalTab(
                      interestProfileId: widget.interestProfileId,
                      profileName: widget.profileName,
                      redFlags: widget.redFlags,
                      greenFlags: widget.greenFlags,
                    ),
                    SafetyRecordsTab(
                      interestProfileId: widget.interestProfileId,
                      profileName: widget.profileName,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
