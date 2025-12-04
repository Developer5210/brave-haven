import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/routes/route_names.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import 'profile_tile.dart';

class ProfileList extends StatelessWidget {
  final List<InterestProfileEntity> profiles;
  final Future<void> Function() onRefresh;

  const ProfileList({
    super.key,
    required this.profiles,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(AiModuleSpacings.lg),
        itemCount: profiles.length,
        itemBuilder: (context, index) {
          final profile = profiles[index];
          return ProfileTile(
            profile: profile,
            onTap: () => context.pushNamed(
              MyRouteNames.aiChat,
              extra: {
                'interestProfileId': profile.profileId,
                'profileName': profile.name,
                'redFlags': <String>[],
                'greenFlags': <String>[],
              },
            ),
          );
        },
      ),
    );
  }
}
