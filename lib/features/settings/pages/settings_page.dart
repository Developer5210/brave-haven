// lib/features/settings/presentation/pages/settings_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../core/service_locator.dart';
import '../../security/presentation/bloc/security_cubit.dart';
import '../widgets/settings_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        SettingsTile(
          title: 'Safety Service Setting',
          subtitle: 'Permanently delete your account and all data',
          onTap: () => context.push(MyRouteNames.safetyServiceSettingsScreen),
        ),
        const SizedBox(height: 12),
        SettingsTile(
          title: 'Manual SOS History',
          subtitle: 'Reset your Original or Stealth PINs',
          onTap: () => context.pushNamed(MyRouteNames.manualSosScreen),
        ),
        const SizedBox(height: 12),
        SettingsTile(
          title: 'Change Pins',
          subtitle: 'Reset your Original or Stealth PINs',
          onTap: () => context.pushNamed(
            MyRouteNames.pinResetSelection,
            extra: {'cubit': sl<SecurityCubit>()},
          ),
        ),
        // const SizedBox(height: 12),
        // SettingsTile(
        //   title: 'Change Password',
        //   subtitle: 'Send password reset link to your email',
        //   onTap: () => context.push(MyRouteNames.changePassword),
        // ),
        // const SizedBox(height: 12),
        // SettingsTile(
        //   title: 'Delete Account',
        //   subtitle: 'Permanently delete your account and all data',
        //   onTap: () => context.push(MyRouteNames.deleteAccount),
        //   isDestructive: true,
        // ),
      ],
    );
  }
}
