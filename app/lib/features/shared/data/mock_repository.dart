import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/demo/demo_seed_data.dart';
import '../domain/models.dart';
import 'api_repositories.dart';

/// Abstract repository contract so Phase 2 FastAPI + PostgreSQL + Firebase
/// adapters can replace [MockClaimFightRepository] cleanly without changing UI.
abstract interface class ClaimFightRepository {
  UserProfile getCurrentUser();
  List<ClaimRecord> getClaims();
  ClaimRecord? getClaimById(String id);
  List<AppNotificationItem> getNotifications();
}

class MockClaimFightRepository implements ClaimFightRepository {
  const MockClaimFightRepository();

  @override
  UserProfile getCurrentUser() => DemoSeedData.demoUser;

  @override
  List<ClaimRecord> getClaims() => List.unmodifiable(DemoSeedData.demoClaims);

  @override
  ClaimRecord? getClaimById(String id) {
    for (final claim in DemoSeedData.demoClaims) {
      if (claim.id == id) return claim;
    }
    return null;
  }

  @override
  List<AppNotificationItem> getNotifications() =>
      List.unmodifiable(DemoSeedData.demoNotifications);
}

final claimFightRepositoryProvider = Provider<ClaimFightRepository>(
  (ref) => const MockClaimFightRepository(),
);

final apiClaimRepositoryProvider = Provider<ApiClaimRepository>(
  (ref) => ApiClaimRepository(),
);

/// Active app locale (`en` or `ta`).
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => const Locale('en');

  void setLocale(Locale locale) {
    if (locale.languageCode == 'en' || locale.languageCode == 'ta') {
      state = locale;
    }
  }

  void toggle() {
    state = state.languageCode == 'en' ? const Locale('ta') : const Locale('en');
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

/// Demo authentication state for frontend navigation testing.
/// Replaced by Firebase Authentication in integration phase.
class SessionController extends Notifier<bool> {
  @override
  bool build() => false;

  void signInDemo() => state = true;
  void signOut() => state = false;
}

final isAuthenticatedProvider = NotifierProvider<SessionController, bool>(
  SessionController.new,
);

/// Currently selected claim context for sidebar links (Documents, Analysis, Appeal, Tracker).
class ActiveClaimIdController extends Notifier<String> {
  @override
  String build() => DemoSeedData.primaryClaim.id;

  void select(String claimId) => state = claimId;
}

final activeClaimIdProvider =
    NotifierProvider<ActiveClaimIdController, String>(
  ActiveClaimIdController.new,
);

class ClaimSearchController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query.trim();

  void clear() => state = '';
}

final claimSearchProvider =
    NotifierProvider<ClaimSearchController, String>(
  ClaimSearchController.new,
);

class NewClaimDraftController extends Notifier<NewClaimDraft> {
  @override
  NewClaimDraft build() => NewClaimDraft();

  void reset() => state = NewClaimDraft();
  void update(NewClaimDraft draft) => state = draft;
}

final newClaimDraftProvider =
    NotifierProvider<NewClaimDraftController, NewClaimDraft>(
  NewClaimDraftController.new,
);

class CreatedClaimsController extends Notifier<List<ClaimRecord>> {
  @override
  List<ClaimRecord> build() => const [];

  void add(ClaimRecord claim) => state = [claim, ...state];
  void clearCreated() => state = const [];
}

final createdClaimsProvider =
    NotifierProvider<CreatedClaimsController, List<ClaimRecord>>(
  CreatedClaimsController.new,
);

final claimsListProvider = Provider<List<ClaimRecord>>((ref) {
  final created = ref.watch(createdClaimsProvider);
  final demo = ref.watch(claimFightRepositoryProvider).getClaims();
  return [...created, ...demo];
});

final activeClaimProvider = Provider<ClaimRecord?>((ref) {
  final id = ref.watch(activeClaimIdProvider);
  for (final claim in ref.watch(createdClaimsProvider)) {
    if (claim.id == id) return claim;
  }
  return ref.watch(claimFightRepositoryProvider).getClaimById(id);
});

final currentUserProvider = FutureProvider<UserProfile>((ref) async {
  if (AppConfig.useMockRepositories) {
    return const MockClaimFightRepository().getCurrentUser();
  }
  return ApiAuthRepository().getCurrentUser();
});

final notificationsProvider = Provider<List<AppNotificationItem>>(
  (ref) => ref.watch(claimFightRepositoryProvider).getNotifications(),
);

class ClaimDocumentsController extends Notifier<List<ClaimDocumentRecord>> {
  @override
  List<ClaimDocumentRecord> build() => [
        ClaimDocumentRecord(
          id: 'DOC-DEMO-001',
          claimId: DemoSeedData.primaryClaim.id,
          name: 'Apex_Health_Care_Plus_DEMO_Policy.pdf',
          category: 'Health Insurance Policy',
          sizeBytes: 248000,
          status: UploadedDocumentStatus.validated,
          uploadedAt: DateTime(2026, 3, 12),
        ),
        ClaimDocumentRecord(
          id: 'DOC-DEMO-002',
          claimId: DemoSeedData.primaryClaim.id,
          name: 'Claim_Rejection_Demo.pdf',
          category: 'Claim Rejection Letter',
          sizeBytes: 184000,
          status: UploadedDocumentStatus.processing,
          uploadedAt: DateTime(2026, 3, 14),
        ),
      ];

  void add(ClaimDocumentRecord document) => state = [document, ...state];
  void remove(String id) => state = state.where((item) => item.id != id).toList();
  void removeCreated() =>
      state = state.where((item) => item.claimId.startsWith('CFA-')).where(
            (item) => item.id.startsWith('DOC-DEMO-') == false,
          ).toList();
  void updateStatus(String id, UploadedDocumentStatus status) {
    state = [
      for (final item in state)
        item.id == id ? item.copyWith(status: status) : item,
    ];
  }
}

final claimDocumentsProvider =
    NotifierProvider<ClaimDocumentsController, List<ClaimDocumentRecord>>(
  ClaimDocumentsController.new,
);

class ClaimEventsController extends Notifier<List<ClaimEventRecord>> {
  @override
  List<ClaimEventRecord> build() => [
        ClaimEventRecord(
          id: 'EVT-001',
          claimId: DemoSeedData.primaryClaim.id,
          title: 'Claim rejection received',
          detail: 'Synthetic demo rejection record dated 14 Mar 2026.',
          timestamp: DateTime(2026, 3, 14, 16, 15),
        ),
        ClaimEventRecord(
          id: 'EVT-002',
          claimId: DemoSeedData.primaryClaim.id,
          title: 'Policy and rejection documents uploaded',
          detail: 'Documents are marked for verification.',
          timestamp: DateTime(2026, 3, 15, 9, 5),
        ),
      ];

  void add(ClaimEventRecord event) => state = [event, ...state];
}

final claimEventsProvider =
    NotifierProvider<ClaimEventsController, List<ClaimEventRecord>>(
  ClaimEventsController.new,
);

class AppealDraftController extends Notifier<AppealDraftRecord?> {
  @override
  AppealDraftRecord? build() => null;

  void setDraft(AppealDraftRecord draft) => state = draft;
}

final appealDraftProvider =
    NotifierProvider<AppealDraftController, AppealDraftRecord?>(
  AppealDraftController.new,
);

class SubmissionController extends Notifier<List<SubmissionRecord>> {
  @override
  List<SubmissionRecord> build() => const [];

  void add(SubmissionRecord record) => state = [record, ...state];
}

final submissionsProvider =
    NotifierProvider<SubmissionController, List<SubmissionRecord>>(
  SubmissionController.new,
);

class ReminderController extends Notifier<List<DateTime>> {
  @override
  List<DateTime> build() => const [];

  void add(DateTime date) => state = [...state, date];
  void remove(DateTime date) => state =
      state.where((item) => item != date).toList();
}

final remindersProvider =
    NotifierProvider<ReminderController, List<DateTime>>(
  ReminderController.new,
);

final unreadNotificationCountProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.isRead).length,
);
