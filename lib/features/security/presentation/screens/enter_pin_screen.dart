// lib/features/security/presentation/screens/enter_pin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/app_colors.dart';
import '../bloc/security_cubit.dart';
import '../bloc/security_state.dart';
import '../widgets/pin_input_widget.dart';

class EnterPinScreen extends StatefulWidget {
  const EnterPinScreen({super.key});

  @override
  State<EnterPinScreen> createState() => _EnterPinScreenState();
}

class _EnterPinScreenState extends State<EnterPinScreen> {
  String _pin = '';

  void _onPinComplete(String pin) => setState(() => _pin = pin);

  void _onContinue() {
    if (_pin.length != 4) {
      _showSnackBar('Please enter 4-digit PIN');
    } else {
      context.read<SecurityCubit>().verifyPin(_pin);
    }
  }

  void _onForgotPin() {
    context.read<SecurityCubit>().checkSecurityQuestionsExist();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SecurityCubit, SecurityState>(
      listener: (context, state) {
        if (state is PinVerifiedOriginal) {
          context.goNamed(MyRouteNames.home);
        } else if (state is PinVerifiedStealth) {
          context.goNamed(MyRouteNames.secretNotes);
        } else if (state is PinVerificationFailed) {
          _showSnackBar(state.message);
        } else if (state is NavigateToRecovery) {
          context.pushNamed(
            MyRouteNames.forgotPin,
            extra: {'cubit': context.read<SecurityCubit>()},
          );
        } else if (state is SecurityQuestionsNotExist) {
          context.pushNamed(
            MyRouteNames.forgotPin,
            extra: {'cubit': context.read<SecurityCubit>()},
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => context.goNamed(MyRouteNames.notes),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter Your PIN',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Enter PIN to unlock secret notes.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 40),
              PinInputWidget(
                onPinComplete: _onPinComplete,
                onButtonPressed: _onContinue,
                buttonText: 'Continue',
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: _onForgotPin,
                  child: Text(
                    'Forgot PIN?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
