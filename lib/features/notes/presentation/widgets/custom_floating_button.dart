import 'package:app/app/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/service_locator.dart';
import '../../../home/presentation/widgets/sos_widget.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';

class CustomFabWithSos extends StatefulWidget {
  final VoidCallback onPressed;

  const CustomFabWithSos({super.key, required this.onPressed});

  @override
  State<CustomFabWithSos> createState() => _CustomFabWithSosState();
}

class _CustomFabWithSosState extends State<CustomFabWithSos> {
  bool _isLoading = false;

  Future<void> _handleLongPress() async {
    setState(() => _isLoading = true);

    try {
      final either = await sl<MyGetUserUC>()(param: null);

      if (!mounted) return;

      setState(() => _isLoading = false);

      either.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Please complete your profile in Settings to enable SOS features.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        },
        (user) {
          ManualSosHandler.showSosDialog(context: context, user: user);
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: _isLoading ? null : _handleLongPress,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: _isLoading ? null : widget.onPressed,
            borderRadius: BorderRadius.circular(28),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.add, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
