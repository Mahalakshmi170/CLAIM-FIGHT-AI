import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/secure_token_store.dart';
import '../../../core/config/app_config.dart';
import '../../../core/demo/demo_seed_data.dart';
import '../../../core/network/api_client.dart';
import '../domain/claim_analysis_models.dart';
import '../domain/models.dart';
import 'api_repositories.dart';

/// Synchronous repository contract for explicitly selected demo data.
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

final claimFightRepositoryProvider = Provider<ClaimFightRepository?>(
  (ref) => ref.watch(useMockRepositoriesProvider)
      ? const MockClaimFightRepository()
      : null,
);

final secureTokenStoreProvider = Provider<SecureTokenStore>(
  (ref) => const SecureTokenStore(),
);

final apiClientProvider = Provider<Dio>((ref) {
  final tokenStore = ref.watch(secureTokenStoreProvider);
  return createApiClient(
    tokenProvider: tokenStore.getToken,
    onUnauthorized: (_) {
      ref.read(isAuthenticatedProvider.notifier).signOut();
      unawaited(
        tokenStore.clear().catchError((Object _) {
          debugPrint('Could not clear the expired authentication token.');
        }),
      );
    },
  );
});

final apiAuthRepositoryProvider = Provider<ApiAuthRepository>(
  (ref) => ApiAuthRepository(
    tokenStore: ref.watch(secureTokenStoreProvider),
    dio: ref.watch(apiClientProvider),
  ),
);

final apiClaimRepositoryProvider = Provider<ApiClaimRepository>(
  (ref) => ApiClaimRepository(
    tokenStore: ref.watch(secureTokenStoreProvider),
    dio: ref.watch(apiClientProvider),
  ),
);

final apiAccountRepositoryProvider = Provider<ApiAccountRepository>(
  (ref) => ApiAccountRepository(
    tokenStore: ref.watch(secureTokenStoreProvider),
    dio: ref.watch(apiClientProvider),
  ),
);

class RepositoryModeController extends Notifier<bool> {
  @override
  bool build() => AppConfig.useMockRepositories;

  void enableDemoMode() => state = true;
  void useConfiguredMode() => state = AppConfig.useMockRepositories;
}

final useMockRepositoriesProvider =
    NotifierProvider<RepositoryModeController, bool>(
      RepositoryModeController.new,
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
    state = state.languageCode == 'en'
        ? const Locale('ta')
        : const Locale('en');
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
  String build() => ref.watch(useMockRepositoriesProvider)
      ? DemoSeedData.primaryClaim.id
      : '';

  void select(String claimId) => state = claimId;
}

final activeClaimIdProvider = NotifierProvider<ActiveClaimIdController, String>(
  ActiveClaimIdController.new,
);

class ClaimSearchController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query.trim();

  void clear() => state = '';
}

final claimSearchProvider = NotifierProvider<ClaimSearchController, String>(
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

final claimsListProvider = FutureProvider<List<ClaimRecord>>((ref) async {
  if (!ref.watch(useMockRepositoriesProvider)) {
    return ref.watch(apiClaimRepositoryProvider).listClaims();
  }
  final created = ref.watch(createdClaimsProvider);
  final demo = ref.watch(claimFightRepositoryProvider)!.getClaims();
  return [...created, ...demo];
});

final claimAnalysisProvider =
    FutureProvider.family<ClaimAnalysisRecord, String>((ref, claimId) async {
      if (ref.watch(useMockRepositoriesProvider)) {
        return ClaimAnalysisRecord.demo(claimId);
      }
      return ref.watch(apiClaimRepositoryProvider).analyzeClaim(claimId);
    });

final activeClaimProvider = Provider<ClaimRecord?>((ref) {
  if (!ref.watch(useMockRepositoriesProvider)) {
    final claims =
        ref.watch(claimsListProvider).asData?.value ?? const <ClaimRecord>[];
    if (claims.isEmpty) return null;
    final selectedId = ref.watch(activeClaimIdProvider);
    for (final claim in claims) {
      if (claim.id == selectedId) return claim;
    }
    return claims.first;
  }
  final id = ref.watch(activeClaimIdProvider);
  for (final claim in ref.watch(createdClaimsProvider)) {
    if (claim.id == id) return claim;
  }
  return ref.watch(claimFightRepositoryProvider)!.getClaimById(id);
});

final currentUserProvider = FutureProvider<UserProfile>((ref) async {
  if (ref.watch(useMockRepositoriesProvider)) {
    return const MockClaimFightRepository().getCurrentUser();
  }
  return ref.watch(apiAuthRepositoryProvider).getCurrentUser();
});

class ClaimDocumentsController extends Notifier<List<ClaimDocumentRecord>> {
  @override
  List<ClaimDocumentRecord> build() => ref.watch(useMockRepositoriesProvider)
      ? [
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
        ]
      : const [];

  void add(ClaimDocumentRecord document) => state = [document, ...state];
  void replaceForClaim(String claimId, List<ClaimDocumentRecord> documents) {
    state = [...state.where((item) => item.claimId != claimId), ...documents];
  }

  void remove(String id) =>
      state = state.where((item) => item.id != id).toList();
  void removeCreated() => state = state
      .where((item) => item.claimId.startsWith('CFA-'))
      .where((item) => item.id.startsWith('DOC-DEMO-') == false)
      .toList();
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

  void add(ClaimEventRecord event) => state = [...state, event];
}

final claimEventsProvider =
    NotifierProvider<ClaimEventsController, List<ClaimEventRecord>>(
      ClaimEventsController.new,
    );

final claimEventsForClaimProvider =
    FutureProvider.family<List<ClaimEventRecord>, String>((ref, claimId) async {
      if (ref.watch(useMockRepositoriesProvider)) {
        final events = ref
            .watch(claimEventsProvider)
            .where((event) => event.claimId == claimId)
            .toList();
        events.sort((left, right) => left.timestamp.compareTo(right.timestamp));
        return events;
      }
      return ref.watch(apiClaimRepositoryProvider).listEvents(claimId);
    });

class AppealDraftController extends Notifier<AppealDraftRecord?> {
  @override
  AppealDraftRecord? build() => null;

  void setDraft(AppealDraftRecord draft) => state = draft;
}

final appealDraftProvider =
    NotifierProvider<AppealDraftController, AppealDraftRecord?>(
      AppealDraftController.new,
    );

final savedAppealDraftsProvider =
    FutureProvider.family<List<AppealDraftRecord>, String>((
      ref,
      claimId,
    ) async {
      if (ref.watch(useMockRepositoriesProvider)) {
        final draft = ref.watch(appealDraftProvider);
        return draft?.claimId == claimId ? [draft!] : const [];
      }
      return ref.watch(apiClaimRepositoryProvider).listAppeals(claimId);
    });

class SubmissionController extends Notifier<List<SubmissionRecord>> {
  @override
  List<SubmissionRecord> build() => const [];

  void add(SubmissionRecord record) => state = [...state, record];
}

final submissionsProvider =
    NotifierProvider<SubmissionController, List<SubmissionRecord>>(
      SubmissionController.new,
    );

final claimSubmissionsProvider =
    FutureProvider.family<List<SubmissionRecord>, String>((ref, claimId) async {
      if (ref.watch(useMockRepositoriesProvider)) {
        final submissions = ref
            .watch(submissionsProvider)
            .where((item) => item.claimId == claimId)
            .toList();
        submissions.sort(
          (left, right) => left.submittedAt.compareTo(right.submittedAt),
        );
        return submissions;
      }
      return ref.watch(apiClaimRepositoryProvider).listSubmissions(claimId);
    });

class DemoNotificationsController extends Notifier<List<AppNotificationItem>> {
  @override
  List<AppNotificationItem> build() =>
      List.unmodifiable(DemoSeedData.demoNotifications);

  void markRead(String notificationId) {
    state = [
      for (final item in state)
        if (item.id == notificationId)
          AppNotificationItem(
            id: item.id,
            claimId: item.claimId,
            title: item.title,
            subtitle: item.subtitle,
            timestampLabel: item.timestampLabel,
            isRead: true,
            provenance: item.provenance,
          )
        else
          item,
    ];
  }

  void markAllRead() {
    state = [
      for (final item in state)
        AppNotificationItem(
          id: item.id,
          claimId: item.claimId,
          title: item.title,
          subtitle: item.subtitle,
          timestampLabel: item.timestampLabel,
          isRead: true,
          provenance: item.provenance,
        ),
    ];
  }
}

final demoNotificationsProvider =
    NotifierProvider<DemoNotificationsController, List<AppNotificationItem>>(
      DemoNotificationsController.new,
    );

final notificationsProvider = FutureProvider<List<AppNotificationItem>>((
  ref,
) async {
  if (ref.watch(useMockRepositoriesProvider)) {
    return ref.watch(demoNotificationsProvider);
  }
  return ref.watch(apiClaimRepositoryProvider).listNotifications();
});

class AccountPreferencesController extends AsyncNotifier<AccountPreferences> {
  @override
  Future<AccountPreferences> build() async {
    if (ref.watch(useMockRepositoriesProvider) ||
        !ref.watch(isAuthenticatedProvider)) {
      return const AccountPreferences.defaults();
    }
    return ref.watch(apiAccountRepositoryProvider).getPreferences();
  }

  Future<void> savePreferences({
    bool? emailNotifications,
    bool? appNotifications,
    String? language,
  }) async {
    final previous = state.asData?.value ?? const AccountPreferences.defaults();
    final requested = previous.copyWith(
      emailNotifications: emailNotifications,
      appNotifications: appNotifications,
      language: language,
    );
    state = AsyncData(requested);
    try {
      final saved =
          ref.read(useMockRepositoriesProvider) ||
              !ref.read(isAuthenticatedProvider)
          ? requested
          : await ref
                .read(apiAccountRepositoryProvider)
                .updatePreferences(requested);
      state = AsyncData(saved);
      ref.read(localeProvider.notifier).setLocale(Locale(saved.language));
    } catch (error, stackTrace) {
      state = AsyncData(previous);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}

final accountPreferencesProvider =
    AsyncNotifierProvider<AccountPreferencesController, AccountPreferences>(
      AccountPreferencesController.new,
    );

class ReminderController extends Notifier<List<DateTime>> {
  @override
  List<DateTime> build() => const [];

  void add(DateTime date) => state = [...state, date];
  void remove(DateTime date) =>
      state = state.where((item) => item != date).toList();
}

final remindersProvider = NotifierProvider<ReminderController, List<DateTime>>(
  ReminderController.new,
);

final unreadNotificationCountProvider = Provider<int>(
  (ref) =>
      ref
          .watch(notificationsProvider)
          .asData
          ?.value
          .where((notification) => !notification.isRead)
          .length ??
      0,
);
