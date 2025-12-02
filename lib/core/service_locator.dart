// lib/core/service_locator.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../features/ai_module/data/datasources/ai_firebase_datasource.dart';
import '../features/ai_module/data/datasources/ai_local_datasource.dart';
import '../features/ai_module/data/repositories/ai_message_repository_impl.dart';
import '../features/ai_module/data/repositories/analytics_repository_impl.dart';
import '../features/ai_module/data/services/voice_transcription_service.dart';
import '../features/ai_module/domain/repositories/ai_message_repository.dart';
import '../features/ai_module/domain/repositories/analytics_repository.dart';
import '../features/ai_module/domain/usecases/delete_message_usecase.dart';
import '../features/ai_module/domain/usecases/get_analytics_summary_usecase.dart';
import '../features/ai_module/domain/usecases/get_messages_usecase.dart';
import '../features/ai_module/domain/usecases/retry_message_usecase.dart';
import '../features/ai_module/domain/usecases/send_text_message_usecase.dart';
import '../features/ai_module/domain/usecases/send_voice_message_usecase.dart';
import '../features/ai_module/presentation/bloc/ai_chat_cubit.dart';
import '../features/ai_module/presentation/bloc/analytics_cubit.dart';
import '../features/interest_profiles/data/datasources/interest_profile_local_datasource.dart';
import '../features/interest_profiles/data/datasources/interest_profile_local_datasource_impl.dart';
import '../features/interest_profiles/data/repositories/interest_profile_repository_impl.dart';
import '../features/interest_profiles/domain/repositories/interest_profile_repository.dart';
import '../features/interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../features/interest_profiles/presentation/bloc/interest_profile_cubit.dart';
import '../features/notes/data/datasources/notes_local_datasource.dart';
import '../features/notes/data/datasources/notes_local_datasource_impl.dart';
import '../features/notes/data/repositories/notes_repository_impl.dart';
import '../features/notes/domain/repositories/notes_repository.dart';
import '../features/notes/domain/usecases/notes_usecases.dart';
import '../features/notes/presentation/bloc/notes_cubit.dart';
import '../features/profile/data/datasources/auth_remote_datasource.dart';
import '../features/profile/data/datasources/auth_remote_datasource_impl.dart';
import '../features/profile/data/datasources/profile_local_datasource.dart';
import '../features/profile/data/datasources/profile_local_datasource_impl.dart';
import '../features/profile/data/datasources/profile_remote_datasource.dart';
import '../features/profile/data/datasources/profile_remote_datasource_impl.dart';
import '../features/profile/data/repositories/auth_repository_impl.dart';
import '../features/profile/data/repositories/profile_local_repository_impl.dart';
import '../features/profile/data/repositories/profile_remote_repository_impl.dart';
import '../features/profile/domain/repositories/auth_repository.dart';
import '../features/profile/domain/repositories/profile_local_repository.dart';
import '../features/profile/domain/repositories/profile_remote_repository.dart';
import '../features/profile/domain/usecases/auth_usecases.dart';
import '../features/profile/domain/usecases/profile_local_usecases.dart';
import '../features/profile/domain/usecases/profile_remote_usecasses.dart';
import '../features/security/data/datasources/pin_local_datasource.dart';
import '../features/security/data/datasources/pin_local_datasource_impl.dart';
import '../features/security/data/datasources/security_questions_local_datasource.dart';
import '../features/security/data/datasources/security_questions_local_datasource_impl.dart';
import '../features/security/data/repositories/pin_repository_impl.dart';
import '../features/security/data/repositories/security_questions_repository_impl.dart';
import '../features/security/domain/repositories/pin_repository.dart';
import '../features/security/domain/repositories/security_questions_repository.dart';
import '../features/security/domain/usecases/pin_usecases.dart';
import '../features/security/domain/usecases/security_questions_usecases.dart';
import '../features/security/presentation/bloc/security_cubit.dart';
import '../features/sync/data/datasources/file_upload_datasource.dart';
import '../features/sync/data/datasources/sync_local_datasource.dart';
import '../features/sync/data/datasources/sync_remote_datasource.dart';
import '../features/sync/data/repositories/sync_repository_impl.dart';
import '../features/sync/domain/repositories/sync_repository.dart';
import '../features/sync/domain/usecases/sync_usecases.dart';
import '../features/trusted_contacts/data/datasources/trusted_contact_local_datasource.dart';
import '../features/trusted_contacts/data/datasources/trusted_contact_local_datasource_impl.dart';
import '../features/trusted_contacts/data/repositories/trusted_contact_local_repository_impl.dart';
import '../features/trusted_contacts/domain/repositories/trusted_contact_local_repository.dart';
import '../features/trusted_contacts/domain/usecases/trusted_contacts_usecases.dart';
import '../features/trusted_contacts/presentation/cubit/trusted_contacts_cubit.dart';
import '../features/wake_words/data/datasources/evidence_and_sos_datasource.dart';
import '../features/wake_words/data/datasources/evidence_and_sos_datasource_impl.dart';
import '../features/wake_words/data/datasources/wake_word_local_datasource.dart';
import '../features/wake_words/data/datasources/wake_word_local_datasource_impl.dart';
import '../features/wake_words/data/datasources/wake_word_native_datasource.dart';
import '../features/wake_words/data/datasources/wake_word_native_datasource_impl.dart';
import '../features/wake_words/data/repositories/evidence_and_sos_repository_impl.dart';
import '../features/wake_words/data/repositories/wake_word_local_repository_impl.dart';
import '../features/wake_words/data/repositories/wake_word_native_repository_impl.dart';
import '../features/wake_words/domain/repositories/evidence_and_sos_repository.dart';
import '../features/wake_words/domain/repositories/wake_word_local_repository.dart';
import '../features/wake_words/domain/repositories/wake_word_native_repository.dart';
import '../features/wake_words/domain/usecases/download/download_evidence_audio_usecase.dart';
import '../features/wake_words/domain/usecases/download/download_wake_word_media_usecase.dart';
import '../features/wake_words/domain/usecases/evidence_and_sos/delete_evidence_usecase.dart';
import '../features/wake_words/domain/usecases/evidence_and_sos/delete_sos_usecase.dart';
import '../features/wake_words/domain/usecases/evidence_and_sos/get_all_evidence_usecase.dart';
import '../features/wake_words/domain/usecases/evidence_and_sos/get_all_sos_usecase.dart';
import '../features/wake_words/domain/usecases/evidence_and_sos/get_recording_status_usecase.dart';
import '../features/wake_words/domain/usecases/evidence_and_sos/save_recording_usecase.dart';
import '../features/wake_words/domain/usecases/local/delete_wake_word_usecase.dart';
import '../features/wake_words/domain/usecases/local/get_all_wake_words_usecase.dart';
import '../features/wake_words/domain/usecases/local/get_unsynced_wake_words_usecase.dart';
import '../features/wake_words/domain/usecases/local/mark_wake_words_synced_usecase.dart';
import '../features/wake_words/domain/usecases/local/save_wake_word_usecase.dart';
import '../features/wake_words/domain/usecases/native/check_model_ready_usecase.dart';
import '../features/wake_words/domain/usecases/native/get_service_status_usecase.dart';
import '../features/wake_words/domain/usecases/native/record_and_recognize_usecase.dart';
import '../features/wake_words/domain/usecases/native/start_service_usecase.dart';
import '../features/wake_words/domain/usecases/native/stop_service_usecase.dart';
import '../features/wake_words/presentation/cubits/evidence_and_sos/evidence_and_sos_cubit.dart';
import '../features/wake_words/presentation/cubits/wake_word_manager/wake_word_manager_cubit.dart';
import '../features/wake_words/presentation/cubits/wake_word_recorder/wake_word_recorder_cubit.dart';
import '../features/wake_words/presentation/cubits/wake_word_service/wake_word_service_cubit.dart';
import 'database_helper.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  // ========== General ==========
  sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
  sl.registerSingleton<DatabaseHelper>(DatabaseHelper.instance);

  // ========== Security Feature ==========
  _security();

  // ========== Notes Feature ==========
  _notes();

  // ========== Trusted Contacts Feature ==========
  _trustedContacts();

  // ========== Interest Profile Feature ==========
  _interestProfile();

  // ========== Wake Words Feature ==========
  _wakeWords();

  // ========== Ai Module Feature ==========
  _aiModule();

  // ========== Other ==========

  // Stores
  // sl.registerSingleton<MyAuthStore>(MyAuthStore());
  // sl.registerSingleton<MyLanguageCubit>(MyLanguageCubit());

  // ========== Use Cases - Local ==========
  sl.registerFactory(() => MySaveOrUpdateUserUC());
  sl.registerFactory(() => MyGetUserUC());

  // ========== Use Cases - Auth ==========
  sl.registerFactory(() => SignUpUseCase());
  sl.registerFactory(() => LoginUseCase());
  sl.registerFactory(() => LogoutUseCase());
  sl.registerFactory(() => CheckAuthStateUseCase());
  sl.registerFactory(() => GetCurrentUserIdUseCase());

  // ========== Use Cases - Remote ==========
  sl.registerFactory(() => SaveUserRemoteUseCase());
  sl.registerFactory(() => GetUserRemoteUseCase());
  sl.registerFactory(() => UpdateUserRemoteUseCase());
  sl.registerFactory(() => SendEmailVerificationUseCase());
  sl.registerFactory(() => CheckEmailVerificationUseCase());
  sl.registerFactory(() => SendPasswordResetUseCase());

  // ========== Data Sources ==========
  sl.registerSingleton<UserLocalDatasource>(UserLocalDatasourceImpl());
  sl.registerSingleton<AuthRemoteDatasource>(AuthRemoteDatasourceImpl());
  sl.registerSingleton<UserRemoteDatasource>(UserRemoteDatasourceImpl());

  // ========== Repositories ==========
  sl.registerSingleton<UserLocalRepository>(UserLocalRepositoryImpl());
  sl.registerSingleton<AuthRepository>(AuthRepositoryImpl());
  sl.registerSingleton<UserRemoteRepository>(UserRemoteRepositoryImpl());

  // ========== Use Cases ==========
  sl.registerFactory(() => ReplaceUserIdPlaceholdersUseCase());
  sl.registerFactory(() => SyncAllDataUseCase());
  sl.registerFactory(() => ForceDeleteRecordUseCase());
  sl.registerFactory(() => GetUnsyncedCountsUseCase());

  sl.registerFactory(() => DownloadAllFirebaseDataUseCase());
  sl.registerFactory(() => CheckUserHasFirestoreDataUseCase());
  sl.registerFactory(() => ClearAllLocalDataUseCase());
  sl.registerFactory(() => GetUnsyncedRecordDetailsUseCase());

  // ========== Data Sources ==========
  sl.registerSingleton<SyncLocalDatasource>(SyncLocalDatasourceImpl());
  sl.registerSingleton<SyncRemoteDatasource>(SyncRemoteDatasourceImpl());
  sl.registerSingleton<FileUploadDatasource>(FileUploadDatasourceImpl());

  // ========== Repository ==========
  sl.registerSingleton<SyncRepository>(SyncRepositoryImpl());

  sl.registerFactory(() => GetCurrentUserEmailUseCase());
  sl.registerFactory(() => ReAuthenticateUseCase());
  sl.registerFactory(() => DeleteAccountUseCase());
  sl.registerFactory(() => CheckIfPasswordChangedUseCase());
}

Future<void> _security() async {
  // Data sources
  sl.registerSingleton<PinLocalDatasource>(PinLocalDatasourceImpl(sl()));

  sl.registerSingleton<SecurityQuestionsLocalDatasource>(
    SecurityQuestionsLocalDatasourceImpl(sl()),
  );

  // Repositories
  sl.registerSingleton<PinRepository>(PinRepositoryImpl(sl()));

  sl.registerSingleton<SecurityQuestionsRepository>(
    SecurityQuestionsRepositoryImpl(sl()),
  );

  // Use cases - PIN
  sl.registerFactory(() => SaveOriginalPinUseCase(sl()));
  sl.registerFactory(() => SaveStealthPinUseCase(sl()));
  sl.registerFactory(() => GetOriginalPinUseCase(sl()));
  sl.registerFactory(() => GetStealthPinUseCase(sl()));
  sl.registerFactory(() => ArePinsExistUseCase(sl()));
  sl.registerFactory(() => DeleteOriginalPinUseCase(sl()));
  sl.registerFactory(() => DeleteStealthPinUseCase(sl()));

  // Use cases - Security Questions
  sl.registerFactory(() => SaveSecurityQuestionsUseCase(sl()));
  sl.registerFactory(() => GetSecurityQuestionsUseCase(sl()));
  sl.registerFactory(() => AreSecurityQuestionsExistUseCase(sl()));
  sl.registerFactory(() => DeleteSecurityQuestionsUseCase(sl()));
  sl.registerFactory(() => IsOriginalPinSetUseCase(sl()));

  // Cubit
  sl.registerFactory(
    () => SecurityCubit(
      arePinsExistUseCase: sl(),
      areSecurityQuestionsExistUseCase: sl(),
      saveOriginalPinUseCase: sl(),
      saveStealthPinUseCase: sl(),
      getOriginalPinUseCase: sl(),
      getStealthPinUseCase: sl(),
      saveSecurityQuestionsUseCase: sl(),
      getSecurityQuestionsUseCase: sl(),
      deleteOriginalPinUseCase: sl(),
      deleteStealthPinUseCase: sl(),
      deleteSecurityQuestionsUseCase: sl(),
      logoutUseCase: sl(),
      clearAllLocalDataUseCase: sl(),
    ),
  );
}

Future<void> _notes() async {
  // Data sources
  sl.registerSingleton<NotesLocalDatasource>(NotesLocalDatasourceImpl(sl()));

  // Repositories
  sl.registerSingleton<NotesRepository>(NotesRepositoryImpl(sl()));

  // Use cases
  sl.registerFactory(() => SaveNoteUseCase(sl()));
  sl.registerFactory(() => UpdateNoteUseCase(sl()));
  sl.registerFactory(() => DeleteNoteUseCase(sl()));
  sl.registerFactory(() => GetAllNotesUseCase(sl()));

  // Cubit (Factory - creates new instance each time)
  sl.registerFactory(
    () => NotesCubit(
      getAllNotesUseCase: sl(),
      saveNoteUseCase: sl(),
      updateNoteUseCase: sl(),
      deleteNoteUseCase: sl(),
      isOriginalPinSetUseCase: sl(),
    ),
  );
}

Future<void> _trustedContacts() async {
  // ==================== Data Layer ====================

  // Datasource
  sl.registerSingleton<TrustedContactLocalDatasource>(
    TrustedContactLocalDatasourceImpl(),
  );

  // Repository
  sl.registerSingleton<TrustedContactLocalRepository>(
    TrustedContactLocalRepositoryImpl(sl()),
  );

  // ==================== Domain Layer ====================

  // Use Cases
  sl.registerFactory(() => SaveTrustedContactUseCase(sl()));
  sl.registerFactory(() => UpdateTrustedContactUseCase(sl()));
  sl.registerFactory(() => DeleteTrustedContactUseCase(sl()));
  sl.registerFactory(() => GetAllTrustedContactsUseCase(sl()));

  // ==================== Presentation Layer ====================

  // Cubit - Register as factory to create new instances
  sl.registerFactory(
    () => TrustedContactsCubit(
      getAllUseCase: sl(),
      saveUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );
}

Future<void> _interestProfile() async {
  // Data sources
  sl.registerLazySingleton<InterestProfileLocalDatasource>(
    () => InterestProfileLocalDatasourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<InterestProfileRepository>(
    () => InterestProfileRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => SaveInterestProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateInterestProfileUseCase(sl()));
  sl.registerLazySingleton(() => DeleteInterestProfileUseCase(sl()));
  sl.registerLazySingleton(() => GetAllInterestProfilesUseCase(sl()));

  // Cubit
  sl.registerFactory(
    () => InterestProfileCubit(
      getAllProfilesUseCase: sl(),
      saveProfileUseCase: sl(),
      updateProfileUseCase: sl(),
      deleteProfileUseCase: sl(),
    ),
  );
}

Future<void> _wakeWords() async {
  // ============================================================
  // WAKE WORDS - DATA SOURCES
  // ============================================================

  sl.registerLazySingleton<WakeWordLocalDatasource>(
    () => WakeWordLocalDatasourceImpl(sl()),
  );

  sl.registerLazySingleton<WakeWordNativeDatasource>(
    () => WakeWordNativeDatasourceImpl(),
  );

  sl.registerLazySingleton<EvidenceAndSosDatasource>(
    () => EvidenceAndSosDatasourceImpl(sl()),
  );

  // ============================================================
  // WAKE WORDS - REPOSITORIES
  // ============================================================

  sl.registerLazySingleton<WakeWordLocalRepository>(
    () => WakeWordLocalRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<WakeWordNativeRepository>(
    () => WakeWordNativeRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<EvidenceAndSosRepository>(
    () => EvidenceAndSosRepositoryImpl(sl()),
  );

  // ============================================================
  // WAKE WORDS - USE CASES (LOCAL)
  // ============================================================

  sl.registerLazySingleton(() => SaveWakeWordUseCase(sl()));
  sl.registerLazySingleton(() => DeleteWakeWordUseCase(sl()));
  sl.registerLazySingleton(() => GetAllWakeWordsUseCase(sl()));
  sl.registerLazySingleton(() => GetUnsyncedWakeWordsUseCase(sl()));
  sl.registerLazySingleton(() => MarkWakeWordsSyncedUseCase(sl()));

  // ============================================================
  // WAKE WORDS - USE CASES (NATIVE)
  // ============================================================

  sl.registerLazySingleton(() => RecordAndRecognizeUseCase(sl()));
  sl.registerLazySingleton(() => StartServiceUseCase(sl()));
  sl.registerLazySingleton(() => StopServiceUseCase(sl()));
  sl.registerLazySingleton(() => GetServiceStatusUseCase(sl()));
  sl.registerLazySingleton(() => CheckModelReadyUseCase(sl()));

  // ============================================================
  // WAKE WORDS - USE CASES (Evidence & SOS)
  // ============================================================

  sl.registerLazySingleton(() => GetAllEvidenceUseCase(sl()));
  sl.registerLazySingleton(() => DeleteEvidenceUseCase(sl()));
  sl.registerLazySingleton(() => GetAllSosUseCase(sl()));
  sl.registerLazySingleton(() => DeleteSosUseCase(sl()));
  sl.registerLazySingleton(() => GetRecordingStatusUseCase(sl()));
  sl.registerLazySingleton(() => SaveRecordingUseCase(sl()));

  // ============================================================
  // WAKE WORDS - USE CASES (DOWNLOAD) (NEW - ADD THESE)
  // ============================================================

  sl.registerLazySingleton(() => DownloadEvidenceAudioUseCase());
  sl.registerLazySingleton(() => DownloadWakeWordMediaUseCase());

  // ============================================================
  // WAKE WORDS - CUBITS
  // ============================================================

  sl.registerFactory(
    () => WakeWordManagerCubit(
      getAllWakeWords: sl(),
      deleteWakeWord: sl(),
      downloadMedia: sl(),
    ),
  );

  sl.registerFactory(
    () => WakeWordRecorderCubit(
      recordAndRecognize: sl(),
      saveWakeWord: sl(),
      checkModelReady: sl(),
    ),
  );

  sl.registerFactory(
    () => WakeWordServiceCubit(
      startService: sl(),
      stopService: sl(),
      getServiceStatus: sl(),
      getAllInterestProfiles: sl(),
      getAllTrustedContacts: sl(),
      getUser: sl(),
    ),
  );

  sl.registerFactory(
    () => EvidenceAndSosCubit(
      getAllEvidence: sl(),
      getAllSos: sl(),
      deleteEvidence: sl(),
      deleteSos: sl(),
      getRecordingStatus: sl(),
      stopAndSaveRecording: sl(),
      downloadEvidenceAudio: sl(),
    ),
  );
}

Future<void> _aiModule() async {
  // ========================================================================
  // DATA SOURCES
  // ========================================================================
  sl.registerLazySingleton<AiFirebaseDatasource>(
    () => AiFirebaseDatasourceImpl(),
  );

  sl.registerLazySingleton<AiLocalDatasource>(
    () => AiLocalDatasourceImpl(dbHelper: sl()),
  );

  sl.registerLazySingleton<VoiceTranscriptionService>(
    () => VoiceTranscriptionServiceImpl(),
  );

  // ========================================================================
  // REPOSITORIES
  // ========================================================================
  sl.registerLazySingleton<AiMessageRepository>(
    () => AiMessageRepositoryImpl(
      firebaseDatasource: sl(),
      localDatasource: sl(),
      transcriptionService: sl(),
    ),
  );

  sl.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(
      firebaseDatasource: sl(),
      localDatasource: sl(),
    ),
  );

  // ========================================================================
  // USE CASES
  // ========================================================================
  sl.registerFactory(() => SendTextMessageUseCase(sl()));
  sl.registerFactory(() => SendVoiceMessageUseCase(sl()));
  sl.registerFactory(() => GetMessagesUseCase(sl()));
  sl.registerFactory(() => RetryMessageUseCase(sl()));
  sl.registerFactory(() => DeleteMessageUseCase(sl()));
  sl.registerFactory(() => GetAnalyticsSummaryUseCase(sl()));

  // ========================================================================
  // CUBITS
  // ========================================================================
  sl.registerFactory(
    () => AiChatCubit(
      sendTextMessageUseCase: sl(),
      sendVoiceMessageUseCase: sl(),
      getMessagesUseCase: sl(),
      retryMessageUseCase: sl(),
      deleteMessageUseCase: sl(),
    ),
  );

  sl.registerFactory(() => AiAnalyticsCubit(getAnalyticsSummaryUseCase: sl()));
}
