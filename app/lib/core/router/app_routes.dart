/// Complete route registry matching the S01–S64 screen matrix.
/// Screen IDs are kept as metadata constants for architecture traceability
/// while keeping visible end-user navigation labels human-friendly.
abstract final class AppRoutes {
  // Phase 1: Public, Auth & Onboarding (S01–S08)
  static const String welcome = '/'; // S01
  static const String login = '/login'; // S02
  static const String register = '/register'; // S03
  static const String verifyOtp = '/verify'; // S04
  static const String forgotPassword = '/forgot-password'; // S05
  static const String resetPassword = '/reset-password'; // S06
  static const String onboarding = '/onboarding'; // S07
  static const String languageSelect = '/language'; // S08

  // Phase 2: Dashboard & Claims (S09–S21)
  static const String dashboard = '/dashboard'; // S09
  static const String profileOverview = '/profile-overview'; // S10
  static const String notifications = '/notifications'; // S11
  static const String support = '/support'; // S12
  static const String claims = '/claims'; // S13
  static const String newClaimIntro = '/claims/new'; // S14
  static const String newClaimInfo = '/claims/new/info'; // S15
  static const String newClaimPolicy = '/claims/new/policy'; // S16
  static const String newClaimRejection = '/claims/new/rejection'; // S17
  static const String newClaimReview = '/claims/new/review'; // S18
  static const String newClaimSuccess = '/claims/new/success'; // S19
  static const String claimDetailPattern = '/claims/:id'; // S20
  static const String claimHistoryPattern = '/claims/:id/history'; // S21

  // Phase 3: Document Management (S22–S30)
  static const String docUploadCenterPattern = '/claims/:id/documents/upload'; // S22
  static const String docCategoryPattern = '/claims/:id/documents/category'; // S23
  static const String docProgressPattern = '/claims/:id/documents/progress'; // S24
  static const String docStatusPattern = '/claims/:id/documents/status'; // S25
  static const String docExtractedPattern = '/documents/:docId/extracted'; // S26
  static const String docPreviewPattern = '/documents/:docId/preview'; // S27
  static const String docValidatePattern = '/documents/:docId/validate'; // S28
  static const String docLibraryPattern = '/claims/:id/documents'; // S29
  static const String docMissingPattern = '/claims/:id/documents/missing'; // S30

  // Phase 4: AI Analysis (S31–S39)
  static const String analysisRunPattern = '/claims/:id/analysis/run'; // S31
  static const String analysisOverviewPattern = '/claims/:id/analysis'; // S32
  static const String rejectionDetailPattern = '/claims/:id/analysis/rejection'; // S33
  static const String policyVerifyPattern = '/claims/:id/analysis/policy'; // S34
  static const String policyPageViewerPattern = '/claims/:id/analysis/policy/page'; // S35
  static const String conflictDetectorPattern = '/claims/:id/analysis/conflicts'; // S36
  static const String medicalComparePattern = '/claims/:id/analysis/evidence'; // S37
  static const String financialBreakdownPattern = '/claims/:id/analysis/financial'; // S38
  static const String findingsPattern = '/claims/:id/analysis/findings'; // S39

  // Phase 5: Appeal Preparation & Review (S40–S51)
  static const String appealOverviewPattern = '/claims/:id/appeal'; // S40
  static const String readinessPattern = '/claims/:id/readiness'; // S41
  static const String evidenceWorkspacePattern = '/claims/:id/evidence'; // S42
  static const String missingEvidencePattern = '/claims/:id/evidence/missing'; // S43
  static const String appealSetupPattern = '/claims/:id/appeal/setup'; // S44
  static const String appealGeneratingPattern = '/claims/:id/appeal/generating'; // S45
  static const String appealPreviewPattern = '/appeals/:appealId/preview'; // S46
  static const String appealEditorPattern = '/appeals/:appealId/edit'; // S47
  static const String appealReviewRunPattern = '/appeals/:appealId/review-run'; // S48
  static const String appealReviewResultsPattern = '/appeals/:appealId/review'; // S49
  static const String appealVerifyPattern = '/appeals/:appealId/verify'; // S50
  static const String appealExportPattern = '/appeals/:appealId/export'; // S51

  // Phase 6: Tracking & Closure (S52–S57)
  static const String trackingPattern = '/claims/:id/tracking'; // S52
  static const String submissionRecordPattern = '/claims/:id/tracking/submission'; // S53
  static const String reminderSetupPattern = '/claims/:id/tracking/reminders/new'; // S54
  static const String activityHistoryPattern = '/claims/:id/tracking/history'; // S55
  static const String statusUpdatePattern = '/claims/:id/tracking/status'; // S56
  static const String caseClosurePattern = '/claims/:id/tracking/closure'; // S57

  // Phase 7: Account & Settings (S58–S64)
  static const String accountProfile = '/account/profile'; // S58
  static const String accountSettings = '/account/settings'; // S59
  static const String accountLanguage = '/account/language'; // S60
  static const String accountPrivacy = '/account/privacy'; // S61
  static const String accountNotifications = '/account/notifications'; // S62
  static const String accountFaq = '/account/faq'; // S63
  static const String accountLegal = '/account/legal'; // S64

  // Convenience path builders
  static String claimDetail(String id) => '/claims/$id';
  static String claimHistory(String id) => '/claims/$id/history';
  static String docUploadCenter(String id) => '/claims/$id/documents/upload';
  static String docLibrary(String id) => '/claims/$id/documents';
  static String analysisOverview(String id) => '/claims/$id/analysis';
  static String policyPageViewer(String id) => '/claims/$id/analysis/policy/page';
  static String appealOverview(String id) => '/claims/$id/appeal';
  static String tracking(String id) => '/claims/$id/tracking';
}
