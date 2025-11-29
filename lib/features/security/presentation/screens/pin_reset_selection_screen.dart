// lib/features/security/presentation/screens/pin_reset_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/security_cubit.dart';
import '../widgets/reset_option_card.dart';
import 'pin_reset_screen.dart';

class PinResetSelectionScreen extends StatelessWidget {
  const PinResetSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reset PIN',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Choose which PIN you want to reset. You can reset one or both PINs.',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 40),
            ResetOptionCard(
              icon: Icons.lock_outline,
              title: 'Reset Original PIN',
              description: 'Reset your main PIN that unlocks Brave Haven',
              color: const Color(0xFF6A4C9C),
              onTap: () => _navigateToReset(context, ResetType.originalOnly),
            ),
            const SizedBox(height: 16),
            ResetOptionCard(
              icon: Icons.visibility_off_outlined,
              title: 'Reset Stealth PIN',
              description: 'Reset your stealth PIN for private mode',
              color: Colors.blue.shade600,
              onTap: () => _navigateToReset(context, ResetType.stealthOnly),
            ),
            const SizedBox(height: 16),
            ResetOptionCard(
              icon: Icons.lock_reset,
              title: 'Reset Both PINs',
              description: 'Reset both your original and stealth PINs',
              color: Colors.orange.shade600,
              onTap: () => _navigateToReset(context, ResetType.both),
            ),
            const SizedBox(height: 16),
            ResetOptionCard(
              icon: Icons.help_outline,
              title: 'Reset Security Questions',
              description: 'Change your security questions and answers',
              color: Colors.green.shade600,
              onTap: () =>
                  _navigateToReset(context, ResetType.securityQuestions),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToReset(BuildContext context, ResetType resetType) {
    context.pushNamed(
      MyRouteNames.pinReset,
      extra: {'cubit': context.read<SecurityCubit>(), 'resetType': resetType},
    );
  }
}
