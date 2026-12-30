import 'package:dio/dio.dart';

import '../../../core/auth/secure_token_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../domain/claim_analysis_models.dart';
import '../domain/models.dart';

class ApiAuthRepository {
  ApiAuthRepository({SecureTokenStore? tokenStore, Dio? dio})
    : _tokenStore = tokenStore ?? const SecureTokenStore(),
      _providedDio = dio;

  final SecureTokenStore _tokenStore;
  final Dio? _providedDio;
  late final Dio _dio =
      _providedDio ?? createApiClient(tokenProvider: _tokenStore.getToken);

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/register',
      data: {'full_name': fullName, 'email': email, 'password': password},
    );
    final token = response.data['access_token'] as String;
    final userId = response.data['user_id'] as String;
    await _tokenStore.saveSession(token: token, userId: userId);
    return token;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final token = response.data['access_token'] as String;
    final userId = response.data['user_id'] as String;
    await _tokenStore.saveSession(token: token, userId: userId);
    return token;
  }

  Future<void> logout() => _tokenStore.clear();

  Future<String?> getToken() => _tokenStore.getToken();

  Future<UserProfile> getCurrentUser() async {
    final response = await _dio.get('/auth/me');
    final data = Map<String, dynamic>.from(response.data as Map);
    final id = data['id'] as String;
    final fullName = data['full_name'] as String;
    final email = data['email'] as String;

    final nameParts = fullName.trim().split(RegExp(r'\s+'));
    final initials = nameParts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return UserProfile(
      id: id,
      fullName: fullName,
      email: email,
      phone: 'Not available',
      cityState: 'Not available',
      initials: initials,
      isDemoUser: false,
    );
  }
}

class ApiClaimRepository {
  ApiClaimRepository({SecureTokenStore? tokenStore, Dio? dio})
    : _tokenStore = tokenStore ?? const SecureTokenStore(),
      _providedDio = dio;

  final SecureTokenStore _tokenStore;
  final Dio? _providedDio;
  late final Dio _dio =
      _providedDio ?? createApiClient(tokenProvider: _tokenStore.getToken);

  Future<List<ClaimRecord>> listClaims() async {
    final response = await _dio.get('/claims');
    final rows = response.data as List<dynamic>;
    final claims = <ClaimRecord>[];
    for (final row in rows) {
      final data = Map<String, dynamic>.from(row as Map);
      final id = data['id'] as String;
      claims.add(_claimFromRow(data, await listDocuments(id)));
    }
    return claims;
  }

  Future<ClaimRecord> createClaim(NewClaimDraft draft) async {
    final response = await _dio.post(
      '/claims',
      data: {
        'hospital_name': draft.hospitalName,
        'insurer_name': draft.insurerName,
        'policy_number': draft.policyNumber,
        'claimed_amount': draft.claimedAmount,
        'approved_amount': draft.approvedAmount,
        'status': draft.rejectionDate == null ? 'draft' : 'rejected',
        'rejection_summary': draft.unknownRejectionWording
            ? 'Insufficient information; extraction pending.'
            : draft.rejectionReason,
      },
    );
    final id = response.data['id'] as String;
    return _claimFromDraft(id, draft);
  }

  Future<List<ClaimDocumentRecord>> listDocuments(String claimId) async {
    final response = await _dio.get('/claims/$claimId/documents');
    final rows = response.data as List<dynamic>;
    return [
      for (final row in rows)
        ClaimDocumentRecord(
          id: row['id'] as String,
          claimId: claimId,
          name: row['name'] as String,
          category: row['category'] as String,
          sizeBytes: row['size_bytes'] as int,
          status: UploadedDocumentStatus.uploaded,
          uploadedAt:
              DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        ),
    ];
  }

  Future<ClaimDocumentRecord> uploadDocument({
    required String claimId,
    required String category,
    required String fileName,
    required List<int> bytes,
  }) async {
    final form = FormData.fromMap({
      'category': category,
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: DioMediaType.parse(switch (fileName
            .toLowerCase()
            .split('.')
            .last) {
          'pdf' => 'application/pdf',
          'txt' => 'text/plain',
          'jpg' || 'jpeg' => 'image/jpeg',
          'png' => 'image/png',
          _ => 'application/octet-stream',
        }),
      ),
    });
    final response = await _dio.post('/claims/$claimId/documents', data: form);
    return ClaimDocumentRecord(
      id: response.data['id'] as String,
      claimId: claimId,
      name: fileName,
      category: category,
      sizeBytes: bytes.length,
      status: UploadedDocumentStatus.uploaded,
      uploadedAt: DateTime.now(),
    );
  }

  Future<void> deleteDocument({
    required String claimId,
    required String documentId,
  }) => _dio.delete('/claims/$claimId/documents/$documentId');

  Future<String> createAppeal({
    required String claimId,
    required String content,
  }) async {
    final response = await _dio.post(
      '/claims/$claimId/appeals',
      data: {'content': content},
    );
    return response.data['id'] as String;
  }

  Future<GeneratedAppeal> generateAppeal(String claimId) async {
    final response = await _dio.post('/claims/$claimId/appeals/generate');
    final data = Map<String, dynamic>.from(response.data as Map);
    final conflicts = (data['conflicts'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    return GeneratedAppeal(
      id: data['id'] as String,
      content: data['content'] as String,
      conflicts: conflicts,
      missingInformation:
          (data['missing_information'] as List<dynamic>? ?? const [])
              .cast<String>(),
    );
  }

  Future<List<AppealDraftRecord>> listAppeals(String claimId) async {
    final response = await _dio.get('/claims/$claimId/appeals');
    final rows = response.data as List<dynamic>;
    return [
      for (final row in rows)
        AppealDraftRecord(
          id: row['id'] as String,
          claimId: claimId,
          title: 'Appeal Draft',
          content: row['content'] as String,
          updatedAt: DateTime.parse(row['updated_at'] as String).toLocal(),
        ),
    ];
  }

  Future<void> updateAppeal({
    required String claimId,
    required String appealId,
    required String content,
  }) async {
    await _dio.put(
      '/claims/$claimId/appeals/$appealId',
      data: {'content': content},
    );
  }

  Future<ClaimAnalysisRecord> analyzeClaim(String claimId) async {
    final response = await _dio.post('/claims/$claimId/analysis');
    final data = Map<String, dynamic>.from(response.data as Map);
    return ClaimAnalysisRecord.fromJson(data);
  }

  Future<void> createEvent({
    required String claimId,
    required String title,
    required String detail,
  }) => _dio.post(
    '/claims/$claimId/events',
    data: FormData.fromMap({'title': title, 'detail': detail}),
    options: Options(contentType: Headers.formUrlEncodedContentType),
  );

  Future<List<SubmissionRecord>> listSubmissions(String claimId) async {
    final response = await _dio.get('/claims/$claimId/submissions');
    final rows = response.data as List<dynamic>;
    return [
      for (final row in rows)
        SubmissionRecord(
          id: row['id'] as String,
          claimId: claimId,
          channel: row['submission_method'] as String,
          insurerName: row['insurer_name'] as String,
          reference: row['reference_number'] as String?,
          submittedAt: DateTime.parse(row['submitted_at'] as String).toLocal(),
        ),
    ];
  }

  Future<SubmissionRecord> recordSubmission({
    required String claimId,
    required DateTime submittedAt,
    required String submissionMethod,
    required String insurerName,
    String? referenceNumber,
  }) async {
    final response = await _dio.post(
      '/claims/$claimId/submissions',
      data: {
        'submitted_at': submittedAt.toUtc().toIso8601String(),
        'submission_method': submissionMethod,
        'insurer_name': insurerName,
        'reference_number': referenceNumber,
      },
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return SubmissionRecord(
      id: data['id'] as String,
      claimId: data['claim_id'] as String,
      channel: data['submission_method'] as String,
      insurerName: data['insurer_name'] as String,
      reference: data['reference_number'] as String?,
      submittedAt: DateTime.parse(data['submitted_at'] as String).toLocal(),
    );
  }

  Future<void> updateClaimStatus({
    required String claimId,
    required ClaimStatus status,
    required String description,
    DateTime? occurredAt,
  }) => _dio.patch(
    '/claims/$claimId/status',
    data: {
      'status': status.apiValue,
      'description': description,
      if (occurredAt != null)
        'occurred_at': occurredAt.toUtc().toIso8601String(),
    },
  );

  Future<List<ClaimEventRecord>> listEvents(String claimId) async {
    final response = await _dio.get('/claims/$claimId/events');
    final rows = response.data as List<dynamic>;
    return [
      for (final row in rows)
        ClaimEventRecord(
          id: row['id'] as String,
          claimId: claimId,
          title: row['title'] as String,
          detail: row['detail'] as String? ?? '',
          timestamp: DateTime.parse(row['created_at'] as String).toLocal(),
          eventType: row['event_type'] as String? ?? 'activity',
          status: row['status'] is String
              ? claimStatusFromApi(row['status'] as String)
              : null,
        ),
    ];
  }

  Future<List<AppNotificationItem>> listNotifications() async {
    final response = await _dio.get('/notifications');
    final rows = response.data as List<dynamic>;
    return [
      for (final row in rows)
        AppNotificationItem(
          id: row['id'] as String,
          claimId: row['claim_id'] as String?,
          title: row['title'] as String,
          subtitle: row['detail'] as String? ?? '',
          timestampLabel: AppFormatters.date(
            DateTime.parse(row['created_at'] as String).toLocal(),
          ),
          isRead: row['is_read'] as bool,
          provenance: DataProvenance.userEntered,
        ),
    ];
  }

  Future<void> markNotificationRead(String notificationId) =>
      _dio.patch('/notifications/$notificationId/read');

  Future<void> markAllNotificationsRead() =>
      _dio.post('/notifications/read-all');

  ClaimRecord _claimFromRow(
    Map<String, dynamic> row,
    List<ClaimDocumentRecord> uploadedDocuments,
  ) {
    final status = claimStatusFromApi(row['status'] as String? ?? 'unknown');
    final matchedCoreCategories = <String>{};
    final documents = <ClaimDocumentItem>[
      for (final document in uploadedDocuments)
        ClaimDocumentItem(
          id: document.id,
          title: document.name,
          category: document.category,
          description: document.category,
          status: DocumentStatus.uploaded,
          isCore: _coreDocumentCategory(document.category) != null,
          fileCount: 1,
          provenance: DataProvenance.extractedFact,
        ),
    ];
    for (final document in uploadedDocuments) {
      final coreCategory = _coreDocumentCategory(document.category);
      if (coreCategory != null) matchedCoreCategories.add(coreCategory);
    }

    for (final requiredDocument in _requiredCoreDocuments) {
      if (!matchedCoreCategories.contains(requiredDocument.key)) {
        documents.add(
          ClaimDocumentItem(
            id: 'required-${row['id']}-${requiredDocument.key}',
            title: requiredDocument.title,
            category: requiredDocument.category,
            description: 'Required claim evidence',
            status: DocumentStatus.missing,
            isCore: true,
            fileCount: 0,
            provenance: DataProvenance.extractedFact,
          ),
        );
      }
    }
    return ClaimRecord(
      id: row['id'] as String,
      hospitalName: row['hospital_name'] as String? ?? '',
      insurerName: row['insurer_name'] as String? ?? '',
      policyName: '',
      policyNumber: row['policy_number'] as String? ?? '',
      admissionDate: DateTime.now(),
      dischargeDate: DateTime.now(),
      rejectionDate: null,
      claimedAmount: row['claimed_amount'] as int? ?? 0,
      approvedAmount: row['approved_amount'] as int? ?? 0,
      sumInsured: 0,
      status: status,
      rejectionReasonTitle: '',
      rejectionReasonSummary: row['rejection_summary'] as String? ?? '',
      readiness: const ReadinessBreakdown(
        documentCompleteness: 0,
        policyEvidence: 0,
        rejectionClarity: 0,
        medicalEvidence: 0,
        missingInfoAssessment: 0,
        inconsistencyAssessment: 0,
      ),
      citedClause: null,
      documents: documents,
      provenance: DataProvenance.extractedFact,
    );
  }

  static const _requiredCoreDocuments = [
    (
      key: 'policy',
      title: 'Health Insurance Policy',
      category: 'Health Insurance Policy',
    ),
    (
      key: 'rejection',
      title: 'Claim Rejection Letter',
      category: 'Claim Rejection Letter',
    ),
    (
      key: 'bill',
      title: 'Hospital Final Bill',
      category: 'Hospital Final Bill',
    ),
    (
      key: 'discharge',
      title: 'Discharge Summary',
      category: 'Discharge Summary',
    ),
    (key: 'medical', title: 'Medical Report', category: 'Medical Report'),
    (
      key: 'claim-form',
      title: 'Claim Submission Form',
      category: 'Claim Submission Document',
    ),
  ];

  String? _coreDocumentCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('policy')) return 'policy';
    if (normalized.contains('rejection')) return 'rejection';
    if (normalized.contains('bill')) return 'bill';
    if (normalized.contains('discharge')) return 'discharge';
    if (normalized.contains('medical')) return 'medical';
    if (normalized.contains('claim submission') ||
        normalized.contains('claim form')) {
      return 'claim-form';
    }
    return null;
  }

  ClaimRecord _claimFromDraft(String id, NewClaimDraft draft) {
    final now = DateTime.now();
    return ClaimRecord(
      id: id,
      hospitalName: draft.hospitalName,
      insurerName: draft.insurerName,
      policyName: draft.policyName,
      policyNumber: draft.policyNumber,
      admissionDate: draft.admissionDate ?? now,
      dischargeDate: draft.dischargeDate ?? now,
      rejectionDate: draft.rejectionDate,
      claimedAmount: draft.claimedAmount,
      approvedAmount: draft.approvedAmount,
      sumInsured: draft.sumInsured,
      status: draft.rejectionDate == null
          ? ClaimStatus.draft
          : ClaimStatus.rejected,
      rejectionReasonTitle: draft.rejectionReason,
      rejectionReasonSummary: draft.unknownRejectionWording
          ? 'Insufficient information; extraction pending.'
          : draft.rejectionReason,
      readiness: const ReadinessBreakdown(
        documentCompleteness: 0,
        policyEvidence: 0,
        rejectionClarity: 0,
        medicalEvidence: 0,
        missingInfoAssessment: 0,
        inconsistencyAssessment: 0,
      ),
      citedClause: null,
      documents: const [],
      provenance: DataProvenance.userEntered,
    );
  }
}

class ApiAccountRepository {
  ApiAccountRepository({SecureTokenStore? tokenStore, Dio? dio})
    : _tokenStore = tokenStore ?? const SecureTokenStore(),
      _providedDio = dio;

  final SecureTokenStore _tokenStore;
  final Dio? _providedDio;
  late final Dio _dio =
      _providedDio ?? createApiClient(tokenProvider: _tokenStore.getToken);

  Future<AccountPreferences> getPreferences() async {
    final response = await _dio.get('/account/preferences');
    return _preferencesFromResponse(response.data);
  }

  Future<AccountPreferences> updatePreferences(
    AccountPreferences preferences,
  ) async {
    final response = await _dio.put(
      '/account/preferences',
      data: {
        'email_notifications': preferences.emailNotifications,
        'app_notifications': preferences.appNotifications,
        'language': preferences.language,
      },
    );
    return _preferencesFromResponse(response.data);
  }

  AccountPreferences _preferencesFromResponse(dynamic value) {
    final data = Map<String, dynamic>.from(value as Map);
    final language = data['language'] as String;
    if (language != 'en' && language != 'ta') {
      throw FormatException('Unsupported account language: $language');
    }
    return AccountPreferences(
      emailNotifications: data['email_notifications'] as bool,
      appNotifications: data['app_notifications'] as bool,
      language: language,
    );
  }
}
