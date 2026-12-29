import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'CLAIM FIGHT AI'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Health Claim Intelligence'**
  String get appTagline;

  /// No description provided for @heroHeadline.
  ///
  /// In en, this message translates to:
  /// **'Don\'t Accept Rejection.\nUnderstand Your Rights.'**
  String get heroHeadline;

  /// No description provided for @heroSubheadline.
  ///
  /// In en, this message translates to:
  /// **'Upload your health insurance policy and rejection letter to verify exact policy clauses, spot missing medical evidence, check preparation readiness, and draft a structured appeal—without guesswork.'**
  String get heroSubheadline;

  /// No description provided for @heroBadge.
  ///
  /// In en, this message translates to:
  /// **'Built for Indian Policyholders • English & தமிழ்'**
  String get heroBadge;

  /// No description provided for @heroCtaAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyse Rejected Claim'**
  String get heroCtaAnalyze;

  /// No description provided for @heroCtaDemo.
  ///
  /// In en, this message translates to:
  /// **'View Demo Case'**
  String get heroCtaDemo;

  /// No description provided for @navHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How It Works'**
  String get navHowItWorks;

  /// No description provided for @navPrivacyTrust.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Trust'**
  String get navPrivacyTrust;

  /// No description provided for @navSampleCase.
  ///
  /// In en, this message translates to:
  /// **'Sample Case'**
  String get navSampleCase;

  /// No description provided for @trustCitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Page-Level Citations'**
  String get trustCitationsTitle;

  /// No description provided for @trustCitationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Every clause links to your uploaded PDF page.'**
  String get trustCitationsDesc;

  /// No description provided for @trustPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'DPDP-Aligned Privacy'**
  String get trustPrivacyTitle;

  /// No description provided for @trustPrivacyDesc.
  ///
  /// In en, this message translates to:
  /// **'Private encrypted storage for your records.'**
  String get trustPrivacyDesc;

  /// No description provided for @trustHonestTitle.
  ///
  /// In en, this message translates to:
  /// **'Honest Assistance'**
  String get trustHonestTitle;

  /// No description provided for @trustHonestDesc.
  ///
  /// In en, this message translates to:
  /// **'No fabricated clauses or approval guarantees.'**
  String get trustHonestDesc;

  /// No description provided for @workflowHeading.
  ///
  /// In en, this message translates to:
  /// **'From Rejection Letter to Organised Appeal'**
  String get workflowHeading;

  /// No description provided for @workflowSubheading.
  ///
  /// In en, this message translates to:
  /// **'A structured, transparent workflow designed to help you gather the right evidence and communicate clearly with your insurer.'**
  String get workflowSubheading;

  /// No description provided for @workflowStep1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Upload Documents'**
  String get workflowStep1Title;

  /// No description provided for @workflowStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Add your policy PDF, rejection letter, hospital bill, and medical records securely.'**
  String get workflowStep1Desc;

  /// No description provided for @workflowStep2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Verify Policy Clauses'**
  String get workflowStep2Title;

  /// No description provided for @workflowStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'AI extracts rejection reasons and retrieves exact policy clauses with page numbers.'**
  String get workflowStep2Desc;

  /// No description provided for @workflowStep3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Check Readiness'**
  String get workflowStep3Title;

  /// No description provided for @workflowStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'See missing evidence, financial breakdowns, and a 100-point preparation scorecard.'**
  String get workflowStep3Desc;

  /// No description provided for @workflowStep4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Draft & Track Appeal'**
  String get workflowStep4Title;

  /// No description provided for @workflowStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Generate an evidence-backed letter in English or Tamil, review it, and track follow-ups.'**
  String get workflowStep4Desc;

  /// No description provided for @footerPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get footerPrivacyPolicy;

  /// No description provided for @footerTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get footerTerms;

  /// No description provided for @demoDataBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO DATA'**
  String get demoDataBadge;

  /// No description provided for @verifiedPdfBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified from PDF'**
  String get verifiedPdfBadge;

  /// No description provided for @aiSuggestedBadge.
  ///
  /// In en, this message translates to:
  /// **'AI-Suggested'**
  String get aiSuggestedBadge;

  /// No description provided for @userEnteredBadge.
  ///
  /// In en, this message translates to:
  /// **'User Entered'**
  String get userEnteredBadge;

  /// No description provided for @assistanceOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistance Only'**
  String get assistanceOnlyTitle;

  /// No description provided for @assistanceOnlyShort.
  ///
  /// In en, this message translates to:
  /// **'Prepares evidence & drafts. Does not issue approval decisions.'**
  String get assistanceOnlyShort;

  /// No description provided for @assistanceOnlyBanner.
  ///
  /// In en, this message translates to:
  /// **'Claim Fight AI provides document analysis and appeal preparation assistance only. It is not an insurer, law firm, or medical authority and never guarantees claim approval.'**
  String get assistanceOnlyBanner;

  /// No description provided for @readinessDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Preparation completeness score only — never insurer approval probability.'**
  String get readinessDisclaimer;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navMyClaims.
  ///
  /// In en, this message translates to:
  /// **'My Claims'**
  String get navMyClaims;

  /// No description provided for @navDocumentCenter.
  ///
  /// In en, this message translates to:
  /// **'Document Center'**
  String get navDocumentCenter;

  /// No description provided for @navAiAnalysis.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis'**
  String get navAiAnalysis;

  /// No description provided for @navAppealWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Appeal Workspace'**
  String get navAppealWorkspace;

  /// No description provided for @navAppealTracker.
  ///
  /// In en, this message translates to:
  /// **'Appeal Tracker'**
  String get navAppealTracker;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navAccountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account & Settings'**
  String get navAccountSettings;

  /// No description provided for @navHelpFaq.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQ'**
  String get navHelpFaq;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get langEnglish;

  /// No description provided for @langTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get langTamil;

  /// No description provided for @actionSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get actionSignIn;

  /// No description provided for @actionGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get actionGetStarted;

  /// No description provided for @actionCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get actionCreateAccount;

  /// No description provided for @actionCreateNewClaim.
  ///
  /// In en, this message translates to:
  /// **'Create New Claim'**
  String get actionCreateNewClaim;

  /// No description provided for @actionOpenClaim.
  ///
  /// In en, this message translates to:
  /// **'Open Claim'**
  String get actionOpenClaim;

  /// No description provided for @actionViewAnalysis.
  ///
  /// In en, this message translates to:
  /// **'View Analysis'**
  String get actionViewAnalysis;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get actionBackToSignIn;

  /// No description provided for @actionReturnToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Return to Sign In'**
  String get actionReturnToSignIn;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionSkipSetup.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get actionSkipSetup;

  /// No description provided for @actionSkipToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Skip to Dashboard'**
  String get actionSkipToDashboard;

  /// No description provided for @actionViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get actionViewAll;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search Claim ID, hospital, or insurer...'**
  String get searchPlaceholder;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get statusUploaded;

  /// No description provided for @statusMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get statusMissing;

  /// No description provided for @statusOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get statusOptional;

  /// No description provided for @statusRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get statusRecommended;

  /// No description provided for @statusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusVerified;

  /// No description provided for @statusInReview.
  ///
  /// In en, this message translates to:
  /// **'In Review'**
  String get statusInReview;

  /// No description provided for @statusComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get statusComplete;

  /// No description provided for @bandReadyForReview.
  ///
  /// In en, this message translates to:
  /// **'Ready for Review'**
  String get bandReadyForReview;

  /// No description provided for @bandMoreEvidenceNeeded.
  ///
  /// In en, this message translates to:
  /// **'More Evidence Needed'**
  String get bandMoreEvidenceNeeded;

  /// No description provided for @bandIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Information Incomplete'**
  String get bandIncomplete;

  /// No description provided for @readinessScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Readiness Score'**
  String get readinessScoreLabel;

  /// No description provided for @claimedAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Claimed Amount'**
  String get claimedAmountLabel;

  /// No description provided for @rejectionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejection Date'**
  String get rejectionDateLabel;

  /// No description provided for @policyClauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Policy Clause'**
  String get policyClauseLabel;

  /// No description provided for @pageReferenceFormat.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pageReferenceFormat(int page);

  /// No description provided for @insufficientInfo.
  ///
  /// In en, this message translates to:
  /// **'Insufficient information to verify'**
  String get insufficientInfo;

  /// No description provided for @phaseComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen Ready for Implementation'**
  String get phaseComingSoonTitle;

  /// No description provided for @phaseComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This screen route is registered in the application shell and will be implemented in its scheduled development phase.'**
  String get phaseComingSoonBody;

  /// No description provided for @moduleOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Onboarding'**
  String get moduleOnboarding;

  /// No description provided for @moduleAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get moduleAuth;

  /// No description provided for @moduleDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get moduleDashboard;

  /// No description provided for @moduleClaims.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get moduleClaims;

  /// No description provided for @moduleDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get moduleDocuments;

  /// No description provided for @moduleAnalysis.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis'**
  String get moduleAnalysis;

  /// No description provided for @moduleAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal Preparation'**
  String get moduleAppeal;

  /// No description provided for @moduleTracking.
  ///
  /// In en, this message translates to:
  /// **'Appeal Tracking'**
  String get moduleTracking;

  /// No description provided for @moduleAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & Settings'**
  String get moduleAccount;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access your claim workspace, uploaded policy documents, and appeal drafts.'**
  String get loginSubtitle;

  /// No description provided for @fieldEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get fieldEmailLabel;

  /// No description provided for @fieldEmailHint.
  ///
  /// In en, this message translates to:
  /// **'arun.kumar@example.in'**
  String get fieldEmailHint;

  /// No description provided for @fieldPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPasswordLabel;

  /// No description provided for @fieldPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get fieldPasswordHint;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginKeepSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Keep me signed in on this device'**
  String get loginKeepSignedIn;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign In to Workspace'**
  String get loginSubmit;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Claim Fight AI?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get loginCreateAccount;

  /// No description provided for @loginSecurityFooter.
  ///
  /// In en, this message translates to:
  /// **'Demo mode uses a mock authentication repository — Firebase Authentication connects in a later phase.'**
  String get loginSecurityFooter;

  /// No description provided for @loginDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo credentials: arun.kumar@example.in / Claim@2026'**
  String get loginDemoHint;

  /// No description provided for @loginUseDemoButton.
  ///
  /// In en, this message translates to:
  /// **'Fill Demo Credentials'**
  String get loginUseDemoButton;

  /// No description provided for @loginErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Check your credentials and try again.'**
  String get loginErrorInvalidCredentials;

  /// No description provided for @loginErrorConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the authentication server. Check your connection and try again.'**
  String get loginErrorConnection;

  /// No description provided for @loginErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The authentication server could not complete your request. Please try again later.'**
  String get loginErrorServer;

  /// No description provided for @passwordResetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset is currently unavailable. Please contact support for help.'**
  String get passwordResetUnavailable;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your Claim Fight AI account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organise your rejected claim documents, verify policy clauses, and prepare an appeal in English or Tamil.'**
  String get registerSubtitle;

  /// No description provided for @fieldFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name (as on policy)'**
  String get fieldFullNameLabel;

  /// No description provided for @fieldFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Arun Kumar'**
  String get fieldFullNameHint;

  /// No description provided for @fieldPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get fieldPhoneLabel;

  /// No description provided for @fieldPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+91 98765 43210'**
  String get fieldPhoneHint;

  /// No description provided for @fieldConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get fieldConfirmPasswordLabel;

  /// No description provided for @fieldConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get fieldConfirmPasswordHint;

  /// No description provided for @fieldNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 characters'**
  String get fieldNewPasswordHint;

  /// No description provided for @registerConsent.
  ///
  /// In en, this message translates to:
  /// **'I consent to private processing of my uploaded insurance and medical documents under the Privacy Policy, and understand Claim Fight AI provides preparation assistance—not legal advice or approval guarantees.'**
  String get registerConsent;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create Account & Verify'**
  String get registerSubmit;

  /// No description provided for @registerAlreadyHave.
  ///
  /// In en, this message translates to:
  /// **'Already registered?'**
  String get registerAlreadyHave;

  /// No description provided for @registerSignInInstead.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get registerSignInInstead;

  /// No description provided for @registerFooter.
  ///
  /// In en, this message translates to:
  /// **'DPDP-aligned data minimisation • Delete your documents anytime'**
  String get registerFooter;

  /// No description provided for @registerErrorEmailExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists in this demo session.'**
  String get registerErrorEmailExists;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit demo verification code for'**
  String get otpSubtitle;

  /// No description provided for @otpFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit verification code'**
  String get otpFieldLabel;

  /// No description provided for @otpChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get otpChangeEmail;

  /// No description provided for @otpResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend available in {seconds}s'**
  String otpResendCountdown(int seconds);

  /// No description provided for @otpResendAction.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get otpResendAction;

  /// No description provided for @otpResendSuccess.
  ///
  /// In en, this message translates to:
  /// **'Demo verification code refreshed locally (no real email/SMS sent).'**
  String get otpResendSuccess;

  /// No description provided for @otpSubmit.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get otpSubmit;

  /// No description provided for @otpMockBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO / MOCK VERIFICATION: No real SMS or email OTP is sent in this frontend phase. Use test code 123456 to continue.'**
  String get otpMockBanner;

  /// No description provided for @otpFillTestCode.
  ///
  /// In en, this message translates to:
  /// **'Use Test Code 123456'**
  String get otpFillTestCode;

  /// No description provided for @otpErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Incorrect demo code. Please enter 123456.'**
  String get otpErrorInvalid;

  /// No description provided for @otpFooter.
  ///
  /// In en, this message translates to:
  /// **'Demo verification • Claim Fight AI'**
  String get otpFooter;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset is currently unavailable. No reset email will be sent and your password will not be changed.'**
  String get forgotSubtitle;

  /// No description provided for @forgotEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered email address'**
  String get forgotEmailLabel;

  /// No description provided for @forgotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Instructions'**
  String get forgotSubmit;

  /// No description provided for @forgotSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo reset instructions ready'**
  String get forgotSuccessTitle;

  /// No description provided for @forgotSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'No real email was sent in mock mode. Proceed directly to set a new demo password for {email}.'**
  String forgotSuccessBody(String email);

  /// No description provided for @forgotProceedReset.
  ///
  /// In en, this message translates to:
  /// **'Continue to Reset Password'**
  String get forgotProceedReset;

  /// No description provided for @forgotFooter.
  ///
  /// In en, this message translates to:
  /// **'Account recovery • Demo mode'**
  String get forgotFooter;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get resetTitle;

  /// No description provided for @resetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Password reset is currently unavailable. Your password will not be changed.'**
  String get resetSubtitle;

  /// No description provided for @resetNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetNewPasswordLabel;

  /// No description provided for @resetNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get resetNewPasswordHint;

  /// No description provided for @resetConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get resetConfirmPasswordHint;

  /// No description provided for @resetRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters long'**
  String get resetRuleLength;

  /// No description provided for @resetRuleComplexity.
  ///
  /// In en, this message translates to:
  /// **'Includes uppercase, lowercase, and a number'**
  String get resetRuleComplexity;

  /// No description provided for @resetSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get resetSubmit;

  /// No description provided for @resetSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Password updated in demo session'**
  String get resetSuccessTitle;

  /// No description provided for @resetSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your demo password has been updated locally. Sign in with your new password.'**
  String get resetSuccessBody;

  /// No description provided for @resetFooter.
  ///
  /// In en, this message translates to:
  /// **'Secure password update • Demo mode'**
  String get resetFooter;

  /// No description provided for @onboardingStepBadge.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStepBadge(int step, int total);

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'How Claim Fight AI Helps You Prepare an Appeal'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Understand what your insurer rejected, verify every detail against your own policy PDF, and organise a complete evidence-backed letter.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingCard1Title.
  ///
  /// In en, this message translates to:
  /// **'Upload & Extract'**
  String get onboardingCard1Title;

  /// No description provided for @onboardingCard1Desc.
  ///
  /// In en, this message translates to:
  /// **'Upload your policy, rejection letter, and hospital bills. Review and correct extracted fields before analysis.'**
  String get onboardingCard1Desc;

  /// No description provided for @onboardingCard2Title.
  ///
  /// In en, this message translates to:
  /// **'Verify Clauses'**
  String get onboardingCard2Title;

  /// No description provided for @onboardingCard2Desc.
  ///
  /// In en, this message translates to:
  /// **'Compare the rejection reason with exact policy wording and PDF page numbers—never fabricated rules.'**
  String get onboardingCard2Desc;

  /// No description provided for @onboardingCard3Title.
  ///
  /// In en, this message translates to:
  /// **'Draft & Track'**
  String get onboardingCard3Title;

  /// No description provided for @onboardingCard3Desc.
  ///
  /// In en, this message translates to:
  /// **'Score your preparation completeness, generate an appeal letter in English or Tamil, and track follow-ups.'**
  String get onboardingCard3Desc;

  /// No description provided for @onboardingImportantNotice.
  ///
  /// In en, this message translates to:
  /// **'Important: Claim Fight AI assists with document organisation and appeal drafting. It cannot predict insurer approval or provide legal representation.'**
  String get onboardingImportantNotice;

  /// No description provided for @onboardingChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get onboardingChooseLanguage;

  /// No description provided for @onboardingFooter.
  ///
  /// In en, this message translates to:
  /// **'Onboarding • Step 1 of 2'**
  String get onboardingFooter;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for navigation, rejection explanations, and generated appeal letters. You can switch anytime in Settings.'**
  String get languageSubtitle;

  /// No description provided for @languageEnglishTitle.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishTitle;

  /// No description provided for @languageEnglishDesc.
  ///
  /// In en, this message translates to:
  /// **'Full interface, policy clause summaries, and formal appeal letters in clear English.'**
  String get languageEnglishDesc;

  /// No description provided for @languageEnglishSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample Explanation'**
  String get languageEnglishSampleLabel;

  /// No description provided for @languageEnglishSampleBody.
  ///
  /// In en, this message translates to:
  /// **'\"Claim CFA-2026-000123 is missing a signed Discharge Summary. Synthetic demo policy Section 5.3.2 (Page 14) notes a 15-day cure window.\"'**
  String get languageEnglishSampleBody;

  /// No description provided for @languageTamilTitle.
  ///
  /// In en, this message translates to:
  /// **'தமிழ் (Tamil)'**
  String get languageTamilTitle;

  /// No description provided for @languageTamilDesc.
  ///
  /// In en, this message translates to:
  /// **'எளிய தமிழில் காப்பீட்டு நிராகரிப்பு விளக்கம், ஆவண சரிபார்ப்பு மற்றும் மேல்முறையீட்டுக் கடிதம்.'**
  String get languageTamilDesc;

  /// No description provided for @languageTamilSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Tamil Preview'**
  String get languageTamilSampleLabel;

  /// No description provided for @languageTamilSampleBody.
  ///
  /// In en, this message translates to:
  /// **'\"கோரிக்கை CFA-2026-000123 க்கு கையொப்பமிட்ட டிஸ்சார்ஜ் சுருக்கம் தேவை. மாதிரி பாலிசி பிரிவு 5.3.2 (பக்கம் 14) 15 நாள் கால அவகாசத்தைக் குறிப்பிடுகிறது.\"'**
  String get languageTamilSampleBody;

  /// No description provided for @languageSelectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get languageSelectedBadge;

  /// No description provided for @languageAvailableBadge.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get languageAvailableBadge;

  /// No description provided for @languageSaveAndOpen.
  ///
  /// In en, this message translates to:
  /// **'Save & Open Dashboard'**
  String get languageSaveAndOpen;

  /// No description provided for @languageFooter.
  ///
  /// In en, this message translates to:
  /// **'Multilingual support • English & தமிழ்'**
  String get languageFooter;

  /// No description provided for @valRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get valRequired;

  /// No description provided for @valEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get valEmailInvalid;

  /// No description provided for @valPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit Indian mobile number.'**
  String get valPhoneInvalid;

  /// No description provided for @valPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long.'**
  String get valPasswordShort;

  /// No description provided for @valPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Include uppercase, lowercase, and at least one number.'**
  String get valPasswordWeak;

  /// No description provided for @valPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get valPasswordMismatch;

  /// No description provided for @valConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your consent before creating an account.'**
  String get valConsentRequired;

  /// No description provided for @valOtpLength.
  ///
  /// In en, this message translates to:
  /// **'Please enter all 6 digits.'**
  String get valOtpLength;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
