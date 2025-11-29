// lib/features/security/presentation/screens/create_pin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/security_cubit.dart';
import '../widgets/pin_input_widget.dart';

class CreatePinScreen extends StatefulWidget {
  final bool isOriginal;
  final bool isResetting;
  final bool resetBoth;

  const CreatePinScreen({
    super.key,
    required this.isOriginal,
    this.isResetting = false,
    this.resetBoth = false,
  });

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  String _pin = '';

  void _onPinComplete(String pin) => setState(() => _pin = pin);

  void _onNext() {
    if (_pin.length != 4) {
      _showSnackBar('Please enter 4-digit PIN');
      return;
    }

    context.pushNamed(
      MyRouteNames.pinConfirm,
      extra: {
        'cubit': context.read<SecurityCubit>(),
        'isOriginal': widget.isOriginal,
        'pins': _pin,
        'isResetting': widget.isResetting,
        'resetBoth': widget.resetBoth,
      },
    );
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
          icon: Icon(
            widget.isOriginal && !widget.isResetting
                ? Icons.close
                : Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () => widget.isOriginal && !widget.isResetting
              ? context.goNamed(MyRouteNames.notes)
              : context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getTitle(),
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
              onButtonPressed: _onNext,
              buttonText: 'Next',
            ),
          ],
        ),
      ),
    );
  }

  String _getTitle() {
    if (widget.isOriginal) {
      return widget.isResetting ? 'Reset Your PIN' : 'Create Your PIN';
    }
    return widget.isResetting ? 'Reset Stealth PIN' : 'Create Stealth PIN';
  }

  String _getDescription() {
    if (widget.isOriginal) {
      return 'Set a 4-digit PIN to keep your Brave Haven extra secure. You\'ll use this PIN every time you log in.';
    }
    return 'Your Stealth PIN unlocks a hidden version of Brave Haven with only simple tasks – for discreet moments when privacy matters.';
  }
}
