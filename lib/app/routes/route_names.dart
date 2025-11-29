abstract class MyRouteNames {
  static const splash = '/splash';

  /// notes
  static const notes = '/notes';
  static const secretNotes = '/notes/secret';
  static const noteDetail = '/notes/note-detail';

  /// security
  static const pinFlow = '/pins';
  static const pinCreate = '/pins/create';
  static const pinConfirm = '/pins/confirm';
  static const pinEnter = '/pins/enter';
  static const securityQuestionsSetup = '/pins/security-questions-setup';
  static const forgotPin = '/pins/forgot-pin';
  static const pinResetSelection = '/pins/pin-reset-selection';
  static const pinReset = '/pins/pin-reset';

  /// Trusted Contacts
  static const trustedEditorScreen = '/trusted-contact-editor';

  /// Interest Profiles
  static const interestProfileEditor = '/interest-profile-editor';
  static const interestProfileView = '/interest-profile-view';

  /// My Profile
  static const myProfile = '/my-profile';
  static const loginSignup = '/my-profile/login-signup';
  static const changePassword = '/my-profile/change-password';
  static const deleteAccount = '/my-profile/delete-account';

  /// AI Chat & Analysis
  static const aiChat = '/ai/chat';
  static const aiAnalysis = '/ai/analysis';
  static const sentimentDetail = '/ai/analysis/sentiment-detail';
  static const toneDetail = '/ai/analysis/tone-detail';
  static const emotionDetail = '/ai/analysis/emotion-detail';
  static const toxicityDetail = '/ai/analysis/toxicity-detail';

  /// Wake Words
  static const wakeWordManager = '/wake-words';
  static const wakeWordRecorder = '/wake-words/record';
  static const wakeWordService = '/wake-words/service';
  static const evidenceAndSos = '/wake-words/evidence';

  /// others to be set
  static const protected = '/protected';
  static const journals = '/journals';
  static const analysisReportScreen = '/analysis-report';
}
