import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../core/native_permission_service.dart';
import '../../../../core/service_locator.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../safety_module/domain/usecases/safety_words_and_services_usecases.dart';
import '../../../trusted_contacts/domain/usecases/trusted_contacts_usecases.dart';

/// Native SOS Service
class NativeSosService {
  static const _platform = MethodChannel('com.mybravehaven.app/manual_sos');

  Future<String> sendSos(MyUserEntity user) async {
    try {
      final result = await _platform.invokeMethod<Map>('triggerManualSos', {
        'userId': user.id,
        'userName': user.name,
        'userEmail': user.email,
        'userPhone': user.phoneNumber,
      });

      if (result?['success'] == true) {
        return result?['message'] ?? 'SOS sent successfully';
      } else {
        throw Exception('SOS failed');
      }
    } on PlatformException catch (e) {
      throw Exception('Platform error: ${e.message}');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}

/// Requirements Check Result
class SosRequirementsResult {
  final bool isValid;
  final String? missingRequirement;

  const SosRequirementsResult({required this.isValid, this.missingRequirement});
}

/// Generic Manual SOS Handler - Use from anywhere
abstract class ManualSosHandler {
  static final _getAllSafetyWords = sl<GetAllSafetyWordsUseCase>();
  static final _getAllTrustedContacts = sl<GetAllTrustedContactsUseCase>();
  static final _getAllInterestProfiles = sl<GetAllInterestProfilesUseCase>();

  static Future<void> showSosDialog({
    required BuildContext context,
    required MyUserEntity? user,
  }) async {
    // Check all requirements
    final requirementsCheck = await _checkAllRequirements(user: user);

    if (!requirementsCheck.isValid) {
      if (context.mounted) {
        _showRequirementsDialog(context, requirementsCheck.missingRequirement!);
      }
      return;
    }

    // All requirements met - show SOS confirmation
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => _SosDialog(user: user!),
      );
    }
  }

  /// Check all safety service requirements
  static Future<SosRequirementsResult> _checkAllRequirements({
    required MyUserEntity? user,
  }) async {
    // 1. Check user profile
    if (user == null || user.name.isEmpty) {
      return const SosRequirementsResult(
        isValid: false,
        missingRequirement:
            'Complete your profile with name, email, and phone number',
      );
    }

    // 2. Check permissions
    final hasMic = await PermissionService.checkMicrophonePermission();
    final hasLocation =
        await PermissionService.checkLocationWhenInUsePermission();

    if (!hasMic || !hasLocation) {
      return const SosRequirementsResult(
        isValid: false,
        missingRequirement: 'Grant Microphone and Location permissions',
      );
    }

    // 3. Check safety words
    final wordsResult = await _getAllSafetyWords(param: null);
    final hasWords = wordsResult.fold(
      (failure) => false,
      (words) => words.isNotEmpty,
    );

    if (!hasWords) {
      return const SosRequirementsResult(
        isValid: false,
        missingRequirement: 'Add at least one safety word',
      );
    }

    // 4. Check trusted contacts
    final contactsResult = await _getAllTrustedContacts(param: null);
    final hasShareableContacts = contactsResult.fold(
      (failure) => false,
      (contacts) => contacts.any((c) => c.shareable),
    );

    if (!hasShareableContacts) {
      return const SosRequirementsResult(
        isValid: false,
        missingRequirement: 'Add at least one shareable trusted contact',
      );
    }

    // 5. Check Partner Profiles
    final profilesResult = await _getAllInterestProfiles(param: null);
    final hasProfiles = profilesResult.fold(
      (failure) => false,
      (profiles) => profiles.isNotEmpty,
    );

    if (!hasProfiles) {
      return const SosRequirementsResult(
        isValid: false,
        missingRequirement: 'Add at least one Partner Profile',
      );
    }

    return const SosRequirementsResult(isValid: true);
  }

  /// Show requirements not met dialog
  static void _showRequirementsDialog(
    BuildContext context,
    String missingRequirement,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange.shade700,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Setup Required',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please complete the safety service setup before sending SOS:',
              style: TextStyle(fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Colors.red.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      missingRequirement,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.pushNamed(MyRouteNames.safetyServiceSettingsScreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Okay'),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar
  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Show success snackbar
  static void _showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SOS Sent Successfully',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(message, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Private SOS Dialog
  static Widget _SosDialog({required MyUserEntity user}) {
    return _SosConfirmationDialog(user: user);
  }
}

/// SOS Confirmation Dialog
class _SosConfirmationDialog extends StatefulWidget {
  final MyUserEntity user;

  const _SosConfirmationDialog({required this.user});

  @override
  State<_SosConfirmationDialog> createState() => _SosConfirmationDialogState();
}

class _SosConfirmationDialogState extends State<_SosConfirmationDialog> {
  bool _isSending = false;

  Future<void> _handleSend() async {
    setState(() => _isSending = true);

    try {
      final message = await NativeSosService().sendSos(widget.user);

      if (!mounted) return;

      Navigator.pop(context);
      ManualSosHandler._showSuccess(context, message);
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ManualSosHandler._showError(
          context,
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: Colors.red.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Send Emergency SOS?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This will immediately notify all your trusted contacts with your current location.',
            style: TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade200, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.amber.shade900,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Make sure this is a real emergency',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
              fontSize: 16,
              color: _isSending ? Colors.grey : null,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _isSending ? null : _handleSend,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 2,
          ),
          child: _isSending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'Send SOS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
