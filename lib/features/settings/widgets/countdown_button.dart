// lib/features/settings/presentation/widgets/countdown_button.dart
import 'package:flutter/material.dart';

class CountdownButton extends StatelessWidget {
  final bool canResend;
  final int countdown;
  final VoidCallback? onPressed;
  final bool isLoading;

  const CountdownButton({
    super.key,
    required this.canResend,
    required this.countdown,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading || !canResend ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6A4C9C),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        disabledBackgroundColor: Colors.grey.shade300,
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(
              canResend ? 'Send Link' : 'Resend ($countdown)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: canResend ? Colors.white : Colors.grey.shade600,
              ),
            ),
    );
  }
}
