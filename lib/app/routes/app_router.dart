// lib/app/routes/app_router.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/service_locator.dart';
import '../../features/ai_module/presentation/bloc/ai_chat_cubit.dart';
import '../../features/ai_module/presentation/bloc/analytics_cubit.dart';
import '../../features/ai_module/presentation/screens/ai_chat_screen.dart';
import '../../features/ai_module/presentation/screens/analytics_screen.dart';
import '../../features/ai_module/presentation/screens/journals_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../features/interest_profiles/presentation/screens/interest_profile_editor_screen.dart';
import '../../features/interest_profiles/presentation/screens/interest_profile_view_screen.dart';
import '../../features/notes/domain/entities/notes_entity.dart';
import '../../features/notes/presentation/bloc/notes_cubit.dart';
import '../../features/notes/presentation/screens/note_details_screen.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/screens/auth_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/safety_module/presentation/bloc/evidence_history_cubit.dart';
import '../../features/safety_module/presentation/bloc/safety_service_settings_cubit.dart';
import '../../features/safety_module/presentation/bloc/service_control_cubit.dart';
import '../../features/safety_module/presentation/screens/evidence_history_screen.dart';
import '../../features/safety_module/presentation/screens/safety_service_settings_screen.dart';
import '../../features/safety_module/presentation/screens/service_control_screen.dart';
import '../../features/security/presentation/bloc/security_cubit.dart';
import '../../features/security/presentation/screens/confirm_pin_screen.dart';
import '../../features/security/presentation/screens/create_pin_screen.dart';
import '../../features/security/presentation/screens/enter_pin_screen.dart';
import '../../features/security/presentation/screens/forgot_pin_screen.dart';
import '../../features/security/presentation/screens/pin_flow_screen.dart';
import '../../features/security/presentation/screens/pin_reset_screen.dart';
import '../../features/security/presentation/screens/pin_reset_selection_screen.dart';
import '../../features/security/presentation/screens/security_questions_setup_screen.dart';
import '../../features/settings/pages/change_password_screen.dart';
import '../../features/settings/pages/delete_account_screen.dart';
import '../../features/splash/bloc/splash_cubit.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/trusted_contacts/domain/entities/trusted_contact_entity.dart';
import '../../features/trusted_contacts/presentation/screens/trusted_contact_editor_screen.dart';
import '../../features/wake_words/presentation/cubits/evidence_and_sos/evidence_and_sos_cubit.dart';
import '../../features/wake_words/presentation/cubits/wake_word_manager/wake_word_manager_cubit.dart';
import '../../features/wake_words/presentation/cubits/wake_word_recorder/wake_word_recorder_cubit.dart';
import '../../features/wake_words/presentation/cubits/wake_word_service/wake_word_service_cubit.dart';
import '../../features/wake_words/presentation/screens/evidence_and_sos_screen.dart';
import '../../features/wake_words/presentation/screens/wake_word_manager_screen.dart';
import '../../features/wake_words/presentation/screens/wake_word_recorder_screen.dart';
import '../../features/wake_words/presentation/screens/wake_word_service_screen.dart';
import 'route_names.dart';

abstract class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: MyRouteNames.splash,
    routes: [
      // ============================================================
      // MAIN APP ROUTES
      // ============================================================
      GoRoute(
        name: MyRouteNames.splash,
        path: MyRouteNames.splash,
        builder: (context, state) => BlocProvider(
          create: (_) => SplashCubit(),
          child: const SplashScreen(),
        ),
      ),

      // ============================================================
      // Notes ROUTES
      // ============================================================

      // Notes
      GoRoute(
        name: MyRouteNames.notes,
        path: MyRouteNames.notes,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<NotesCubit>(), // Use service locator
          child: const NotesScreen(isSecret: false),
        ),
      ),

      // Secret Notes
      GoRoute(
        name: MyRouteNames.secretNotes,
        path: MyRouteNames.secretNotes,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<NotesCubit>(), // Use service locator
          child: const NotesScreen(isSecret: true),
        ),
      ),

      // Note Detail
      GoRoute(
        name: MyRouteNames.noteDetail,
        path: MyRouteNames.noteDetail,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as NotesCubit;
          final isSecret = extra['isSecret'] as bool;
          final note = extra['note'] as NotesEntity?;
          return BlocProvider.value(
            value: cubit,
            child: NoteDetailsScreen(isSecret: isSecret, note: note),
          );
        },
      ),

      // ============================================================
      // SECURITY/PIN ROUTES
      // ============================================================

      // PIN Flow Entry Point
      GoRoute(
        name: MyRouteNames.pinFlow,
        path: MyRouteNames.pinFlow,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<SecurityCubit>()..checkPinsExist(),
          child: const PinFlowScreen(),
        ),
      ),

      // Create PIN Screen
      GoRoute(
        name: MyRouteNames.pinCreate,
        path: MyRouteNames.pinCreate,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;
          final isOriginal = extra['isOriginal'] as bool? ?? true;
          final isResetting = extra['isResetting'] as bool? ?? false;
          final resetBoth = extra['resetBoth'] as bool? ?? false;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: CreatePinScreen(
              isOriginal: isOriginal,
              isResetting: isResetting,
              resetBoth: resetBoth,
            ),
          );
        },
      ),

      // Confirm PIN Screen
      GoRoute(
        name: MyRouteNames.pinConfirm,
        path: MyRouteNames.pinConfirm,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;
          final isOriginal = extra['isOriginal'] as bool? ?? true;
          final pin = extra['pins'] as String? ?? '';
          final isResetting = extra['isResetting'] as bool? ?? false;
          final resetBoth = extra['resetBoth'] as bool? ?? false;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: ConfirmPinScreen(
              isOriginal: isOriginal,
              pin: pin,
              isResetting: isResetting,
              resetBoth: resetBoth,
            ),
          );
        },
      ),

      // Enter PIN Screen
      GoRoute(
        name: MyRouteNames.pinEnter,
        path: MyRouteNames.pinEnter,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: const EnterPinScreen(),
          );
        },
      ),

      // Security Questions Setup Screen
      GoRoute(
        name: MyRouteNames.securityQuestionsSetup,
        path: MyRouteNames.securityQuestionsSetup,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: const SecurityQuestionsSetupScreen(),
          );
        },
      ),

      // Forgot PIN Screen
      GoRoute(
        name: MyRouteNames.forgotPin,
        path: MyRouteNames.forgotPin,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: const ForgotPinScreen(),
          );
        },
      ),

      // PIN Reset Selection Screen
      GoRoute(
        name: MyRouteNames.pinResetSelection,
        path: MyRouteNames.pinResetSelection,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: const PinResetSelectionScreen(),
          );
        },
      ),

      // PIN Reset Screen
      GoRoute(
        name: MyRouteNames.pinReset,
        path: MyRouteNames.pinReset,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final cubit = extra['cubit'] as SecurityCubit?;
          final resetType = extra['resetType'] as ResetType;

          return BlocProvider.value(
            value: cubit ?? sl<SecurityCubit>(),
            child: PinResetScreen(resetType: resetType),
          );
        },
      ),

      // ============================================================
      // TRUSTED CONTACTS ROUTES
      // ============================================================
      GoRoute(
        name: MyRouteNames.trustedEditorScreen,
        path: MyRouteNames.trustedEditorScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final contact = extra['contact'] as TrustedContactEntity?;
          return TrustedContactEditorScreen(contact: contact);
        },
      ),

      // ============================================================
      // INTEREST PROFILES ROUTES
      // ============================================================
      GoRoute(
        name: MyRouteNames.interestProfileEditor,
        path: MyRouteNames.interestProfileEditor,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final entity = extra['interestProfile'] as InterestProfileEntity?;
          return InterestProfileEditorScreen(entity: entity);
        },
      ),

      GoRoute(
        name: MyRouteNames.interestProfileView,
        path: MyRouteNames.interestProfileView,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final entity = extra['interestProfile'] as InterestProfileEntity;
          return InterestProfileViewScreen(entity: entity);
        },
      ),

      // ============================================================
      // My Profile
      // ============================================================
      GoRoute(
        name: MyRouteNames.myProfile,
        path: MyRouteNames.myProfile,
        builder: (context, state) => const MyProfileDetailScreen(),
      ),

      GoRoute(
        name: MyRouteNames.loginSignup,
        path: MyRouteNames.loginSignup,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final bloc = extra['bloc'] as ProfileBloc;
          final initialTab = extra['initialTab'] as int;
          return LoginSignupScreen(bloc: bloc, initialTab: initialTab);
        },
      ),

      GoRoute(
        name: MyRouteNames.changePassword,
        path: MyRouteNames.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),

      GoRoute(
        name: MyRouteNames.deleteAccount,
        path: MyRouteNames.deleteAccount,
        builder: (context, state) => const DeleteAccountScreen(),
      ),

      // ============================================================
      // AI Chat & Analysis
      // ============================================================
      GoRoute(
        name: MyRouteNames.aiChat,
        path: MyRouteNames.aiChat,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final ipID = extra['interestProfileId'] as String;
          print(ipID);
          final profileName = extra['profileName'] as String;
          final redFlags = extra['redFlags'] as List<String>;
          final greenFlags = extra['greenFlags'] as List<String>;
          return BlocProvider<AiChatCubit>(
            create: (context) => sl<AiChatCubit>(),
            child: AiChatScreen(
              interestProfileId: ipID,
              profileName: profileName,
              greenFlags: redFlags,
              redFlags: greenFlags,
            ),
          );
        },
      ),

      GoRoute(
        name: MyRouteNames.aiAnalytics,
        path: MyRouteNames.aiAnalytics,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final ipID = extra['interestProfileId'] as String;
          final profileName = extra['profileName'] as String;
          final redFlags = extra['redFlags'] as List<String>;
          final greenFlags = extra['greenFlags'] as List<String>;
          return BlocProvider<AiAnalyticsCubit>(
            create: (context) => sl<AiAnalyticsCubit>(),
            child: AiAnalyticsScreen(
              interestProfileId: ipID,
              profileName: profileName,
              greenFlags: redFlags,
              redFlags: greenFlags,
            ),
          );
        },
      ),

      // ============================================================
      // WAKE WORDS ROUTES (NEW - ADD THESE)
      // ============================================================

      /// Wake Words Manager - Main list screen with CRUD operations
      GoRoute(
        name: MyRouteNames.wakeWordManager,
        path: MyRouteNames.wakeWordManager,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<WakeWordManagerCubit>()..loadWakeWords(),
          child: const WakeWordManagerScreen(),
        ),
      ),

      /// Wake Words Recorder - Record new wake words
      GoRoute(
        name: MyRouteNames.wakeWordRecorder,
        path: MyRouteNames.wakeWordRecorder,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<WakeWordRecorderCubit>(),
          child: const WakeWordRecorderScreen(),
        ),
      ),

      /// Wake Words Service - Control background service
      GoRoute(
        name: MyRouteNames.wakeWordService,
        path: MyRouteNames.wakeWordService,
        builder: (context, state) => BlocProvider(
          lazy: false,
          create: (_) => sl<WakeWordServiceCubit>()..initialize(),
          child: const WakeWordServiceScreen(),
        ),
      ),

      /// Evidence & SOS Timeline - View all detections
      GoRoute(
        name: MyRouteNames.evidenceAndSos,
        path: MyRouteNames.evidenceAndSos,
        builder: (context, state) => BlocProvider.value(
          value: sl<EvidenceAndSosCubit>(),
          child: const EvidenceAndSosScreen(),
        ),
      ),

      GoRoute(
        name: MyRouteNames.safetyServiceSettingsScreen,
        path: MyRouteNames.safetyServiceSettingsScreen,
        builder: (context, state) => BlocProvider.value(
          value: sl<SafetyServiceSettingsCubit>(),
          child: const SafetyServiceSettingsScreen(),
        ),
      ),

      GoRoute(
        name: MyRouteNames.evidenceHistoryScreen,
        path: MyRouteNames.evidenceHistoryScreen,
        builder: (context, state) => BlocProvider.value(
          value: sl<EvidenceHistoryCubit>(),
          child: const EvidenceHistoryScreen(),
        ),
      ),

      GoRoute(
        name: MyRouteNames.serviceControlScreen,
        path: MyRouteNames.serviceControlScreen,
        builder: (context, state) => BlocProvider.value(
          value: sl<ServiceControlCubit>(),
          child: const ServiceControlScreen(),
        ),
      ),

      // ============================================================
      // OTHER APP ROUTES
      // ============================================================
      GoRoute(
        name: MyRouteNames.journals,
        path: MyRouteNames.journals,
        builder: (context, state) => MyDailyJournalProfilesScreen(),
      ),

      GoRoute(
        name: MyRouteNames.protected,
        path: MyRouteNames.protected,
        builder: (context, state) => const MyHomeScreen(),
      ),
    ],
  );
}
