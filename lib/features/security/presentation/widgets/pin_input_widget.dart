// lib/features/security/presentation/widgets/pin_input_widget.dart
import 'package:app/app/themes/app_colors.dart';
import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/material.dart';

class PinInputWidget extends StatefulWidget {
  final Function(String) onPinComplete;
  final VoidCallback onButtonPressed;
  final String buttonText;

  const PinInputWidget({
    super.key,
    required this.onPinComplete,
    required this.onButtonPressed,
    required this.buttonText,
  });

  @override
  State<PinInputWidget> createState() => _PinInputWidgetState();
}

class _PinInputWidgetState extends State<PinInputWidget> {
  String _pin = '';

  Color get _primaryColor => AppColors.primary;

  void _onNumberPressed(String number) {
    if (_pin.length < 4) {
      setState(() {
        _pin += number;
        widget.onPinComplete(_pin);
      });
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        widget.onPinComplete(_pin);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPinDisplay(),
        const SizedBox(height: 32),
        AppButtons.custom(
          text: widget.buttonText,
          onPressed: widget.onButtonPressed,
        ),
        const SizedBox(height: 24),
        _buildNumberPad(),
      ],
    );
  }

  Widget _buildPinDisplay() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            border: Border.all(
              color: index < _pin.length ? _primaryColor : Colors.grey.shade300,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              index < _pin.length ? '●' : '',
              style: TextStyle(fontSize: 24, color: _primaryColor),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNumberPad() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildNumberRow(['1', '2', '3']),
          const SizedBox(height: 12),
          _buildNumberRow(['4', '5', '6']),
          const SizedBox(height: 12),
          _buildNumberRow(['7', '8', '9']),
          const SizedBox(height: 12),
          _buildNumberRow(['.', '0', '←']),
        ],
      ),
    );
  }

  Widget _buildNumberRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numbers.map((num) => _buildNumberButton(num)).toList(),
    );
  }

  Widget _buildNumberButton(String number) {
    final isBackspace = number == '←';
    final isPlaceholder = number == '.';

    return GestureDetector(
      onTap: isPlaceholder
          ? null
          : () {
              if (isBackspace) {
                _onBackspace();
              } else {
                _onNumberPressed(number);
              }
            },
      child: Container(
        width: 72,
        height: 56,
        decoration: BoxDecoration(
          color: isBackspace
              ? Colors.blue.shade100
              : isPlaceholder
              ? Colors.transparent
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: isBackspace
              ? const Icon(Icons.backspace_outlined, color: Colors.blue)
              : Text(
                  number,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: isPlaceholder ? Colors.transparent : Colors.black,
                  ),
                ),
        ),
      ),
    );
  }
}
