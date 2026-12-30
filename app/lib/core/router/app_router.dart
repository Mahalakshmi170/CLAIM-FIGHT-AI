import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/shared/data/mock_repository.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/otp_verification_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/onboarding/presentation/language_selection_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/profile/presentation/profile_overview_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/support/presentation/support_center_screen.dart';
import '../../features/claims/presentation/claims_list_screen.dart';
import '../../features/claims/presentation/new_claim_screens.dart';
import '../../features/claims/presentation/rejection_review_screens.dart';
import '../../features/claims/presentation/claim_detail_screens.dart';
import '../../features/shared/presentation/remaining_screens.dart';
import '../responsive/adaptive_scaffold.dart';
import 'app_routes.dart';

/// Complete GoRouter configuration registering all 64 routes (S01–S64).
/// Phase 0 implements S01 (Welcome) and S09 (Dashboard) live, while S02–S64
/// render structured placeholders ready to be replaced phase by phase.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    redirect: (context, state) {
      final path = state.uri.path;
      final isPublic = {
        AppRoutes.welcome,
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.verifyOtp,
        AppRoutes.forgotPassword,
        AppRoutes.resetPassword,
        AppRoutes.onboarding,
        AppRoutes.languageSelect,
      }.contains(path);
      final isAuthenticated = ref.read(isAuthenticatedProvider);
      if (!isAuthenticated && !isPublic) return AppRoutes.login;
      if (isAuthenticated &&
          {
            AppRoutes.login,
            AppRoutes.register,
            AppRoutes.verifyOtp,
            AppRoutes.forgotPassword,
            AppRoutes.resetPassword,
          }.contains(path)) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      // S01–S08: Public, Auth & Onboarding (minimal header shell)
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (_, _) => const OtpVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.languageSelect,
        builder: (_, _) => const LanguageSelectionScreen(),
      ),

      // S14–S19: Focused New Claim Wizard Shell
      GoRoute(
        path: AppRoutes.newClaimIntro,
        builder: (_, _) => const NewClaimIntroScreen(),
      ),
      GoRoute(
        path: AppRoutes.newClaimInfo,
        builder: (_, _) => const ClaimInformationScreen(),
      ),
      GoRoute(
        path: AppRoutes.newClaimPolicy,
        builder: (_, _) => const PolicyInformationScreen(),
      ),
      GoRoute(
        path: AppRoutes.newClaimRejection,
        builder: (_, _) => const RejectionInformationScreen(),
      ),
      GoRoute(
        path: AppRoutes.newClaimReview,
        builder: (_, _) => const ClaimReviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.newClaimSuccess,
        builder: (_, _) => const ClaimCreationSuccessScreen(),
      ),

      // Authenticated Workspace Shell (50 screens: S09–S13, S20–S64)
      ShellRoute(
        builder: (context, state, child) =>
            AdaptiveScaffold(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.profileOverview,
            builder: (_, _) => const ProfileOverviewScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.support,
            builder: (_, _) => const SupportCenterScreen(),
          ),
          GoRoute(
            path: AppRoutes.claims,
            builder: (_, _) => const ClaimsListScreen(),
          ),
          GoRoute(
            path: AppRoutes.claimDetailPattern,
            builder: (context, state) =>
                ClaimDetailScreen(claimId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.claimHistoryPattern,
            builder: (_, state) =>
                ClaimHistoryScreen(claimId: state.pathParameters['id']!),
          ),

          // Phase 3: Documents (S22–S30)
          _document(
            AppRoutes.docUploadCenterPattern,
            'S22',
            'Document Upload Center',
          ),
          _document(
            AppRoutes.docCategoryPattern,
            'S23',
            'Document Category Selection',
          ),
          _document(
            AppRoutes.docProgressPattern,
            'S24',
            'Multi-Document Upload Progress',
          ),
          _document(
            AppRoutes.docStatusPattern,
            'S25',
            'Document Processing Status',
          ),
          _feature(
            AppRoutes.docExtractedPattern,
            'S26',
            'Extracted Document Information',
            'Documents',
          ),
          _feature(
            AppRoutes.docPreviewPattern,
            'S27',
            'Document Preview / PDF Viewer',
            'Documents',
          ),
          _feature(
            AppRoutes.docValidatePattern,
            'S28',
            'Document Validation and Correction',
            'Documents',
          ),
          _document(AppRoutes.docLibraryPattern, 'S29', 'Document Library'),
          _document(AppRoutes.docMissingPattern, 'S30', 'Missing Documents'),

          // Phase 4: AI Analysis (S31–S39)
          _analysis(
            AppRoutes.analysisRunPattern,
            'S31',
            'AI Analysis Processing',
          ),
          _analysis(
            AppRoutes.analysisOverviewPattern,
            'S32',
            'AI Rejection Analysis Overview',
          ),
          _analysis(
            AppRoutes.rejectionDetailPattern,
            'S33',
            'Rejection Reason Detailed Explanation',
          ),
          _analysis(
            AppRoutes.policyVerifyPattern,
            'S34',
            'Policy Clause Verification',
          ),
          _feature(
            AppRoutes.policyPageViewerPattern,
            'S35',
            'Policy Page Reference Viewer',
            'Policy Verification',
          ),
          _analysis(
            AppRoutes.conflictDetectorPattern,
            'S36',
            'Policy-Rejection Conflict Detector',
          ),
          _analysis(
            AppRoutes.medicalComparePattern,
            'S37',
            'Medical Evidence Comparison',
          ),
          _analysis(
            AppRoutes.financialBreakdownPattern,
            'S38',
            'Medical Bill and Financial Breakdown',
          ),
          _analysis(
            AppRoutes.findingsPattern,
            'S39',
            'AI Findings and Recommendations',
          ),

          // Phase 5: Appeal Preparation & Review (S40–S51)
          _appeal(
            AppRoutes.appealOverviewPattern,
            'S40',
            'Appeal Preparation Overview',
          ),
          GoRoute(
            path: AppRoutes.readinessPattern,
            builder: (_, state) =>
                ReadinessWorkspaceScreen(claimId: state.pathParameters['id']!),
          ),
          _feature(
            AppRoutes.evidenceWorkspacePattern,
            'S42',
            'Evidence Organisation Workspace',
            'Evidence',
          ),
          _feature(
            AppRoutes.missingEvidencePattern,
            'S43',
            'Missing Evidence Checklist',
            'Evidence',
          ),
          _appeal(
            AppRoutes.appealSetupPattern,
            'S44',
            'Appeal Letter Generation Setup',
          ),
          _appeal(
            AppRoutes.appealGeneratingPattern,
            'S45',
            'AI Appeal Letter Generator',
          ),
          _appeal(
            AppRoutes.appealPreviewPattern,
            'S46',
            'Generated Appeal Letter Preview',
          ),
          _appeal(AppRoutes.appealEditorPattern, 'S47', 'Appeal Draft Editor'),
          _feature(
            AppRoutes.appealReviewRunPattern,
            'S48',
            'AI Appeal Draft Reviewer',
            'Appeal Reviewer',
          ),
          _feature(
            AppRoutes.appealReviewResultsPattern,
            'S49',
            'Appeal Review Results',
            'Appeal Reviewer',
          ),
          _feature(
            AppRoutes.appealVerifyPattern,
            'S50',
            'Final Appeal Verification',
            'Appeal',
          ),
          _feature(
            AppRoutes.appealExportPattern,
            'S51',
            'Appeal Document Export / Download Success',
            'Appeal',
          ),

          // Phase 6: Tracking & Closure (S52–S57)
          _tracking(
            AppRoutes.trackingPattern,
            'S52',
            'Complete Appeal Journey Tracker',
          ),
          _tracking(
            AppRoutes.submissionRecordPattern,
            'S53',
            'Appeal Submission Record',
          ),
          _tracking(
            AppRoutes.reminderSetupPattern,
            'S54',
            'Follow-up Reminder Setup',
          ),
          _tracking(
            AppRoutes.activityHistoryPattern,
            'S55',
            'Follow-up Activity History',
          ),
          _tracking(
            AppRoutes.statusUpdatePattern,
            'S56',
            'Appeal Status Update',
          ),
          _tracking(
            AppRoutes.caseClosurePattern,
            'S57',
            'Case Closure / Completion Summary',
          ),

          // Phase 7: Account & Settings (S58–S64)
          GoRoute(
            path: AppRoutes.accountProfile,
            builder: (_, _) => const ProfileOverviewScreen(),
          ),
          GoRoute(
            path: AppRoutes.accountSettings,
            builder: (_, _) => const AccountFeatureScreen(
              screenId: 'S59',
              title: 'Account Settings',
            ),
          ),
          _account(
            AppRoutes.accountLanguage,
            'S60',
            'Language and Accessibility Settings',
          ),
          GoRoute(
            path: AppRoutes.accountPrivacy,
            builder: (_, _) => const AccountFeatureScreen(
              screenId: 'S61',
              title: 'Privacy and Security Settings',
            ),
          ),
          GoRoute(
            path: AppRoutes.accountNotifications,
            builder: (_, _) => const AccountFeatureScreen(
              screenId: 'S62',
              title: 'Notification Preferences',
            ),
          ),
          GoRoute(
            path: AppRoutes.accountFaq,
            builder: (_, _) => const SupportCenterScreen(),
          ),
          GoRoute(
            path: AppRoutes.accountLegal,
            builder: (_, _) => const FeatureScreen(
              screenId: 'S64',
              title: 'About and Legal Information',
              module: 'Legal',
              claimId: '',
            ),
          ),
        ],
      ),
    ],
  );
  ref.listen(isAuthenticatedProvider, (previous, next) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});

GoRoute _feature(String path, String screenId, String title, String module) {
  return GoRoute(
    path: path,
    builder: (_, state) => FeatureScreen(
      screenId: screenId,
      title: title,
      module: module,
      claimId:
          state.pathParameters['id'] ??
          state.pathParameters['docId'] ??
          state.pathParameters['appealId'] ??
          '',
    ),
  );
}

GoRoute _document(String path, String screenId, String title) {
  return GoRoute(
    path: path,
    builder: (_, state) => DocumentWorkspaceScreen(
      claimId: state.pathParameters['id']!,
      screenId: screenId,
      title: title,
    ),
  );
}

GoRoute _analysis(String path, String screenId, String title) {
  return GoRoute(
    path: path,
    builder: (_, state) => AnalysisWorkspaceScreen(
      claimId: state.pathParameters['id']!,
      screenId: screenId,
      title: title,
    ),
  );
}

GoRoute _appeal(String path, String screenId, String title) {
  return GoRoute(
    path: path,
    builder: (_, state) => AppealWorkspaceScreen(
      claimId: state.pathParameters['id']!,
      screenId: screenId,
      title: title,
    ),
  );
}

GoRoute _tracking(String path, String screenId, String title) {
  return GoRoute(
    path: path,
    builder: (_, state) => TrackingWorkspaceScreen(
      claimId: state.pathParameters['id']!,
      screenId: screenId,
      title: title,
    ),
  );
}

GoRoute _account(String path, String screenId, String title) {
  return GoRoute(
    path: path,
    builder: (_, _) => AccountFeatureScreen(screenId: screenId, title: title),
  );
}
