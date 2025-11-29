// lib/features/security/presentation/screens/confirm_pin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/security_cubit.dart';
import '../bloc/security_state.dart';
import '../widgets/pin_input_widget.dart';

class ConfirmPinScreen extends StatefulWidget {
  final bool isOriginal;
  final String pin;
  final bool isResetting;
  final bool resetBoth;

  const ConfirmPinScreen({
    super.key,
    required this.isOriginal,
    required this.pin,
    this.isResetting = false,
    this.resetBoth = false,
  });

  @override
  State<ConfirmPinScreen> createState() => _ConfirmPinScreenState();
}

class _ConfirmPinScreenState extends State<ConfirmPinScreen> {
  String _confirmPin = '';

  void _onPinComplete(String pin) => setState(() => _confirmPin = pin);

  void _onConfirm() {
    if (_confirmPin != widget.pin) {
      _showSnackBar('PINs do not match');
      return;
    }

    if (widget.isOriginal) {
      context.read<SecurityCubit>().saveOriginalPin(widget.pin);

      if (widget.resetBoth) {
        context.pushNamed(
          MyRouteNames.pinCreate,
          extra: {
            'cubit': context.read<SecurityCubit>(),
            'isOriginal': false,
            'isResetting': true,
          },
        );
      } else if (widget.isResetting) {
        _showSnackBar('PIN reset successfully');
        context.goNamed(MyRouteNames.pinEnter);
      } else {
        context.pushNamed(
          MyRouteNames.pinCreate,
          extra: {'cubit': context.read<SecurityCubit>(), 'isOriginal': false},
        );
      }
    } else {
      context.read<SecurityCubit>().saveStealthPin(widget.pin);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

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
      body: BlocListener<SecurityCubit, SecurityState>(
        listener: (context, state) {
          if (state is SecurityError) {
            _showSnackBar(state.message);
          } else if (state is PinSaved) {
            if (!widget.isOriginal && !widget.isResetting) {
              context.pushNamed(
                MyRouteNames.securityQuestionsSetup,
                extra: {'cubit': context.read<SecurityCubit>()},
              );
            } else if (widget.isResetting) {
              _showSnackBar('PIN reset successfully');
              context.goNamed(MyRouteNames.pinEnter);
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isOriginal
                    ? 'Confirm Your PIN'
                    : 'Confirm Your Stealth PIN',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _getDescription(),
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 40),
              PinInputWidget(
                onPinComplete: _onPinComplete,
                onButtonPressed: _onConfirm,
                buttonText: 'Confirm & Save',
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDescription() {
    if (widget.isOriginal) {
      return 'Re-enter your PIN to confirm. This ensures you\'ve set it correctly.';
    }
    return 'Your Stealth PIN unlocks a hidden version of Brave Haven with only simple tasks – for discreet moments when privacy matters.';
  }
}
