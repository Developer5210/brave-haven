import 'package:app/app/routes/route_names.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
