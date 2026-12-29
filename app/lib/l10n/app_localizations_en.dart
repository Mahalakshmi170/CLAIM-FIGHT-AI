// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CLAIM FIGHT AI';

  @override
  String get appTagline => 'Health Claim Intelligence';

  @override
  String get heroHeadline =>
      'Don\'t Accept Rejection.\nUnderstand Your Rights.';

  @override
  String get heroSubheadline =>
      'Upload your health insurance policy and rejection letter to verify exact policy clauses, spot missing medical evidence, check preparation readiness, and draft a structured appeal—without guesswork.';

  @override
  String get heroBadge => 'Built for Indian Policyholders • English & தமிழ்';

  @override
  String get heroCtaAnalyze => 'Analyse Rejected Claim';

  @override
  String get heroCtaDemo => 'View Demo Case';

  @override
  String get navHowItWorks => 'How It Works';

  @override
  String get navPrivacyTrust => 'Privacy & Trust';

  @override
  String get navSampleCase => 'Sample Case';

  @override
  String get trustCitationsTitle => 'Page-Level Citations';

  @override
  String get trustCitationsDesc =>
      'Every clause links to your uploaded PDF page.';

  @override
  String get trustPrivacyTitle => 'DPDP-Aligned Privacy';

  @override
  String get trustPrivacyDesc => 'Private encrypted storage for your records.';

  @override
  String get trustHonestTitle => 'Honest Assistance';

  @override
  String get trustHonestDesc => 'No fabricated clauses or approval guarantees.';

  @override
  String get workflowHeading => 'From Rejection Letter to Organised Appeal';

  @override
  String get workflowSubheading =>
      'A structured, transparent workflow designed to help you gather the right evidence and communicate clearly with your insurer.';

  @override
  String get workflowStep1Title => '1. Upload Documents';

  @override
  String get workflowStep1Desc =>
      'Add your policy PDF, rejection letter, hospital bill, and medical records securely.';

  @override
  String get workflowStep2Title => '2. Verify Policy Clauses';

  @override
  String get workflowStep2Desc =>
      'AI extracts rejection reasons and retrieves exact policy clauses with page numbers.';

  @override
  String get workflowStep3Title => '3. Check Readiness';

  @override
  String get workflowStep3Desc =>
      'See missing evidence, financial breakdowns, and a 100-point preparation scorecard.';

  @override
  String get workflowStep4Title => '4. Draft & Track Appeal';

  @override
  String get workflowStep4Desc =>
      'Generate an evidence-backed letter in English or Tamil, review it, and track follow-ups.';

  @override
  String get footerPrivacyPolicy => 'Privacy Policy';

  @override
  String get footerTerms => 'Terms';

  @override
  String get demoDataBadge => 'DEMO DATA';

  @override
  String get verifiedPdfBadge => 'Verified from PDF';

  @override
  String get aiSuggestedBadge => 'AI-Suggested';

  @override
  String get userEnteredBadge => 'User Entered';

  @override
  String get assistanceOnlyTitle => 'Assistance Only';

  @override
  String get assistanceOnlyShort =>
      'Prepares evidence & drafts. Does not issue approval decisions.';

  @override
  String get assistanceOnlyBanner =>
      'Claim Fight AI provides document analysis and appeal preparation assistance only. It is not an insurer, law firm, or medical authority and never guarantees claim approval.';

  @override
  String get readinessDisclaimer =>
      'Preparation completeness score only — never insurer approval probability.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navMyClaims => 'My Claims';

  @override
  String get navDocumentCenter => 'Document Center';

  @override
  String get navAiAnalysis => 'AI Analysis';

  @override
  String get navAppealWorkspace => 'Appeal Workspace';

  @override
  String get navAppealTracker => 'Appeal Tracker';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navAccountSettings => 'Account & Settings';

  @override
  String get navHelpFaq => 'Help & FAQ';

  @override
  String get langEnglish => 'EN';

  @override
  String get langTamil => 'தமிழ்';

  @override
  String get actionSignIn => 'Sign In';

  @override
  String get actionGetStarted => 'Get Started';

  @override
  String get actionCreateAccount => 'Create account';

  @override
  String get actionCreateNewClaim => 'Create New Claim';

  @override
  String get actionOpenClaim => 'Open Claim';

  @override
  String get actionViewAnalysis => 'View Analysis';

  @override
  String get actionBack => 'Back';

  @override
  String get actionBackToSignIn => 'Back to Sign In';

  @override
  String get actionReturnToSignIn => 'Return to Sign In';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionSkipSetup => 'Skip setup';

  @override
  String get actionSkipToDashboard => 'Skip to Dashboard';

  @override
  String get actionViewAll => 'View all';

  @override
  String get searchPlaceholder => 'Search Claim ID, hospital, or insurer...';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusUploaded => 'Uploaded';

  @override
  String get statusMissing => 'Missing';

  @override
  String get statusOptional => 'Optional';

  @override
  String get statusRecommended => 'Recommended';

  @override
  String get statusVerified => 'Verified';

  @override
  String get statusInReview => 'In Review';

  @override
  String get statusComplete => 'Complete';

  @override
  String get bandReadyForReview => 'Ready for Review';

  @override
  String get bandMoreEvidenceNeeded => 'More Evidence Needed';

  @override
  String get bandIncomplete => 'Information Incomplete';

  @override
  String get readinessScoreLabel => 'Readiness Score';

  @override
  String get claimedAmountLabel => 'Claimed Amount';

  @override
  String get rejectionDateLabel => 'Rejection Date';

  @override
  String get policyClauseLabel => 'Policy Clause';

  @override
  String pageReferenceFormat(int page) {
    return 'Page $page';
  }

  @override
  String get insufficientInfo => 'Insufficient information to verify';

  @override
  String get phaseComingSoonTitle => 'Screen Ready for Implementation';

  @override
  String get phaseComingSoonBody =>
      'This screen route is registered in the application shell and will be implemented in its scheduled development phase.';

  @override
  String get moduleOnboarding => 'Onboarding';

  @override
  String get moduleAuth => 'Authentication';

  @override
  String get moduleDashboard => 'Dashboard';

  @override
  String get moduleClaims => 'Claims';

  @override
  String get moduleDocuments => 'Documents';

  @override
  String get moduleAnalysis => 'AI Analysis';

  @override
  String get moduleAppeal => 'Appeal Preparation';

  @override
  String get moduleTracking => 'Appeal Tracking';

  @override
  String get moduleAccount => 'Account & Settings';

  @override
  String get loginTitle => 'Sign in to your account';

  @override
  String get loginSubtitle =>
      'Access your claim workspace, uploaded policy documents, and appeal drafts.';

  @override
  String get fieldEmailLabel => 'Email address';

  @override
  String get fieldEmailHint => 'arun.kumar@example.in';

  @override
  String get fieldPasswordLabel => 'Password';

  @override
  String get fieldPasswordHint => 'Enter your password';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginKeepSignedIn => 'Keep me signed in on this device';

  @override
  String get loginSubmit => 'Sign In to Workspace';

  @override
  String get loginNoAccount => 'New to Claim Fight AI?';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get loginSecurityFooter =>
      'Demo mode uses a mock authentication repository — Firebase Authentication connects in a later phase.';

  @override
  String get loginDemoHint =>
      'Demo credentials: arun.kumar@example.in / Claim@2026';

  @override
  String get loginUseDemoButton => 'Fill Demo Credentials';

  @override
  String get loginErrorInvalidCredentials =>
      'Invalid email or password. Check your credentials and try again.';

  @override
  String get loginErrorConnection =>
      'Could not connect to the authentication server. Check your connection and try again.';

  @override
  String get loginErrorServer =>
      'The authentication server could not complete your request. Please try again later.';

  @override
  String get passwordResetUnavailable =>
      'Password reset is currently unavailable. Please contact support for help.';

  @override
  String get registerTitle => 'Create your Claim Fight AI account';

  @override
  String get registerSubtitle =>
      'Organise your rejected claim documents, verify policy clauses, and prepare an appeal in English or Tamil.';

  @override
  String get fieldFullNameLabel => 'Full name (as on policy)';

  @override
  String get fieldFullNameHint => 'e.g. Arun Kumar';

  @override
  String get fieldPhoneLabel => 'Mobile number';

  @override
  String get fieldPhoneHint => '+91 98765 43210';

  @override
  String get fieldConfirmPasswordLabel => 'Confirm password';

  @override
  String get fieldConfirmPasswordHint => 'Re-enter password';

  @override
  String get fieldNewPasswordHint => 'Minimum 8 characters';

  @override
  String get registerConsent =>
      'I consent to private processing of my uploaded insurance and medical documents under the Privacy Policy, and understand Claim Fight AI provides preparation assistance—not legal advice or approval guarantees.';

  @override
  String get registerSubmit => 'Create Account & Verify';

  @override
  String get registerAlreadyHave => 'Already registered?';

  @override
  String get registerSignInInstead => 'Sign in instead';

  @override
  String get registerFooter =>
      'DPDP-aligned data minimisation • Delete your documents anytime';

  @override
  String get registerErrorEmailExists =>
      'An account with this email already exists in this demo session.';

  @override
  String get otpTitle => 'Verify your email address';

  @override
  String get otpSubtitle => 'Enter the 6-digit demo verification code for';

  @override
  String get otpFieldLabel => '6-digit verification code';

  @override
  String get otpChangeEmail => 'Change email';

  @override
  String otpResendCountdown(int seconds) {
    return 'Resend available in ${seconds}s';
  }

  @override
  String get otpResendAction => 'Resend Code';

  @override
  String get otpResendSuccess =>
      'Demo verification code refreshed locally (no real email/SMS sent).';

  @override
  String get otpSubmit => 'Verify & Continue';

  @override
  String get otpMockBanner =>
      'DEMO / MOCK VERIFICATION: No real SMS or email OTP is sent in this frontend phase. Use test code 123456 to continue.';

  @override
  String get otpFillTestCode => 'Use Test Code 123456';

  @override
  String get otpErrorInvalid => 'Incorrect demo code. Please enter 123456.';

  @override
  String get otpFooter => 'Demo verification • Claim Fight AI';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotSubtitle =>
      'Password reset is currently unavailable. No reset email will be sent and your password will not be changed.';

  @override
  String get forgotEmailLabel => 'Registered email address';

  @override
  String get forgotSubmit => 'Send Reset Instructions';

  @override
  String get forgotSuccessTitle => 'Demo reset instructions ready';

  @override
  String forgotSuccessBody(String email) {
    return 'No real email was sent in mock mode. Proceed directly to set a new demo password for $email.';
  }

  @override
  String get forgotProceedReset => 'Continue to Reset Password';

  @override
  String get forgotFooter => 'Account recovery • Demo mode';

  @override
  String get resetTitle => 'Choose a new password';

  @override
  String get resetSubtitle =>
      'Password reset is currently unavailable. Your password will not be changed.';

  @override
  String get resetNewPasswordLabel => 'New password';

  @override
  String get resetNewPasswordHint => 'Enter new password';

  @override
  String get resetConfirmPasswordHint => 'Re-enter new password';

  @override
  String get resetRuleLength => 'At least 8 characters long';

  @override
  String get resetRuleComplexity =>
      'Includes uppercase, lowercase, and a number';

  @override
  String get resetSubmit => 'Update Password';

  @override
  String get resetSuccessTitle => 'Password updated in demo session';

  @override
  String get resetSuccessBody =>
      'Your demo password has been updated locally. Sign in with your new password.';

  @override
  String get resetFooter => 'Secure password update • Demo mode';

  @override
  String onboardingStepBadge(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingTitle =>
      'How Claim Fight AI Helps You Prepare an Appeal';

  @override
  String get onboardingSubtitle =>
      'Understand what your insurer rejected, verify every detail against your own policy PDF, and organise a complete evidence-backed letter.';

  @override
  String get onboardingCard1Title => 'Upload & Extract';

  @override
  String get onboardingCard1Desc =>
      'Upload your policy, rejection letter, and hospital bills. Review and correct extracted fields before analysis.';

  @override
  String get onboardingCard2Title => 'Verify Clauses';

  @override
  String get onboardingCard2Desc =>
      'Compare the rejection reason with exact policy wording and PDF page numbers—never fabricated rules.';

  @override
  String get onboardingCard3Title => 'Draft & Track';

  @override
  String get onboardingCard3Desc =>
      'Score your preparation completeness, generate an appeal letter in English or Tamil, and track follow-ups.';

  @override
  String get onboardingImportantNotice =>
      'Important: Claim Fight AI assists with document organisation and appeal drafting. It cannot predict insurer approval or provide legal representation.';

  @override
  String get onboardingChooseLanguage => 'Choose Language';

  @override
  String get onboardingFooter => 'Onboarding • Step 1 of 2';

  @override
  String get languageTitle => 'Select your preferred language';

  @override
  String get languageSubtitle =>
      'Choose the language for navigation, rejection explanations, and generated appeal letters. You can switch anytime in Settings.';

  @override
  String get languageEnglishTitle => 'English';

  @override
  String get languageEnglishDesc =>
      'Full interface, policy clause summaries, and formal appeal letters in clear English.';

  @override
  String get languageEnglishSampleLabel => 'Sample Explanation';

  @override
  String get languageEnglishSampleBody =>
      '\"Claim CFA-2026-000123 is missing a signed Discharge Summary. Synthetic demo policy Section 5.3.2 (Page 14) notes a 15-day cure window.\"';

  @override
  String get languageTamilTitle => 'தமிழ் (Tamil)';

  @override
  String get languageTamilDesc =>
      'எளிய தமிழில் காப்பீட்டு நிராகரிப்பு விளக்கம், ஆவண சரிபார்ப்பு மற்றும் மேல்முறையீட்டுக் கடிதம்.';

  @override
  String get languageTamilSampleLabel => 'Tamil Preview';

  @override
  String get languageTamilSampleBody =>
      '\"கோரிக்கை CFA-2026-000123 க்கு கையொப்பமிட்ட டிஸ்சார்ஜ் சுருக்கம் தேவை. மாதிரி பாலிசி பிரிவு 5.3.2 (பக்கம் 14) 15 நாள் கால அவகாசத்தைக் குறிப்பிடுகிறது.\"';

  @override
  String get languageSelectedBadge => 'Selected';

  @override
  String get languageAvailableBadge => 'Available';

  @override
  String get languageSaveAndOpen => 'Save & Open Dashboard';

  @override
  String get languageFooter => 'Multilingual support • English & தமிழ்';

  @override
  String get valRequired => 'This field is required.';

  @override
  String get valEmailInvalid => 'Please enter a valid email address.';

  @override
  String get valPhoneInvalid =>
      'Please enter a valid 10-digit Indian mobile number.';

  @override
  String get valPasswordShort => 'Password must be at least 8 characters long.';

  @override
  String get valPasswordWeak =>
      'Include uppercase, lowercase, and at least one number.';

  @override
  String get valPasswordMismatch => 'Passwords do not match.';

  @override
  String get valConsentRequired =>
      'Please confirm your consent before creating an account.';

  @override
  String get valOtpLength => 'Please enter all 6 digits.';
}
