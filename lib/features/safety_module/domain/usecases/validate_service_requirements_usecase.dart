//
import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/native_permission_service.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../../trusted_contacts/domain/usecases/trusted_contacts_usecases.dart';
import 'safety_words_and_services_usecases.dart';

// ========== Service Requirements Result ==========
class ServiceRequirementsResult {
  final bool isReady;
  final List<String> missingRequirements;

  // Individual checks
  final bool hasUserProfile;
  final bool hasMicrophonePermission;
  final bool hasLocationPermission;
  final bool hasBackgroundLocationPermission;
  final bool hasSafetyWords;
  final bool hasShareableContacts;
  final bool hasInterestProfiles;

  const ServiceRequirementsResult({
    required this.isReady,
    required this.missingRequirements,
    required this.hasUserProfile,
    required this.hasMicrophonePermission,
    required this.hasLocationPermission,
    required this.hasBackgroundLocationPermission,
    required this.hasSafetyWords,
    required this.hasShareableContacts,
    required this.hasInterestProfiles,
  });
}

// ========== Validate Service Requirements Use Case ==========
class ValidateServiceRequirementsUseCase
    implements MyUseCase<Either<Failure, ServiceRequirementsResult>, NoParams> {
  final MyGetUserUC getUser;
  final GetAllSafetyWordsUseCase getAllSafetyWords;
  final GetAllTrustedContactsUseCase getAllTrustedContacts;
  final GetAllInterestProfilesUseCase getAllInterestProfiles;

  ValidateServiceRequirementsUseCase({
    required this.getUser,
    required this.getAllSafetyWords,
    required this.getAllTrustedContacts,
    required this.getAllInterestProfiles,
  });

  @override
  Future<Either<Failure, ServiceRequirementsResult>> call({
    required NoParams param,
  }) async {
    try {
      final missingItems = <String>[];

      // 1. Check User Profile
      bool hasUserProfile = false;
      final userResult = await getUser(param: null);
      userResult.fold(
        (failure) => hasUserProfile = false,
        (user) => hasUserProfile = user.name.isNotEmpty,
      );
      if (!hasUserProfile) {
        missingItems.add('User profile with name is required');
      }

      // 2. Check Permissions
      final hasMic = await PermissionService.checkMicrophonePermission();
      if (!hasMic) {
        missingItems.add('Microphone permission is required');
      }

      final hasLoc = await PermissionService.checkLocationWhenInUsePermission();
      if (!hasLoc) {
        missingItems.add('Location permission is required');
      }

      final hasBackLoc =
          await PermissionService.checkLocationAlwaysPermission();
      if (!hasBackLoc) {
        missingItems.add('Background location permission is recommended');
      }

      // 3. Check Safety Words
      bool hasSafetyWords = false;
      int safetyWordsCount = 0;
      final safetyWordsResult = await getAllSafetyWords(param: null);
      safetyWordsResult.fold((failure) => hasSafetyWords = false, (words) {
        safetyWordsCount = words.length;
        hasSafetyWords = words.isNotEmpty;
      });
      if (!hasSafetyWords) {
        missingItems.add('At least one safety word is required');
      }

      // 4. Check Shareable Contacts
      bool hasShareableContacts = false;
      int shareableCount = 0;
      final contactsResult = await getAllTrustedContacts(param: null);
      contactsResult.fold((failure) => hasShareableContacts = false, (
        contacts,
      ) {
        shareableCount = contacts.where((c) => c.shareable).length;
        hasShareableContacts = shareableCount > 0;
      });
      if (!hasShareableContacts) {
        missingItems.add('At least one shareable trusted contact is required');
      }

      // 5. Check Interest Profiles
      bool hasProfiles = false;
      int profilesCount = 0;
      final profilesResult = await getAllInterestProfiles(param: null);
      profilesResult.fold((failure) => hasProfiles = false, (profiles) {
        profilesCount = profiles.length;
        hasProfiles = profiles.isNotEmpty;
      });
      if (!hasProfiles) {
        missingItems.add('At least one interest profile is required');
      }

      final isReady = missingItems.isEmpty;

      return Right(
        ServiceRequirementsResult(
          isReady: isReady,
          missingRequirements: missingItems,
          hasUserProfile: hasUserProfile,
          hasMicrophonePermission: hasMic,
          hasLocationPermission: hasLoc,
          hasBackgroundLocationPermission: hasBackLoc,
          hasSafetyWords: hasSafetyWords,
          hasShareableContacts: hasShareableContacts,
          hasInterestProfiles: hasProfiles,
        ),
      );
    } catch (e) {
      return Left(ServerFailure('Failed to validate requirements: $e'));
    }
  }
}
