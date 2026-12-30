import 'package:dio/dio.dart';

import '../../../core/auth/secure_token_store.dart';
import '../../../core/network/api_client.dart';
import '../domain/models.dart';

class ApiAuthRepository {
  ApiAuthRepository({
    SecureTokenStore? tokenStore,
  }) : _tokenStore = tokenStore ?? const SecureTokenStore();

  final SecureTokenStore _tokenStore;
  late final Dio _dio = createApiClient(
    tokenProvider: _tokenStore.getToken,
  );

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/register',
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
      },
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
  ApiClaimRepository({
    SecureTokenStore? tokenStore,
  }) : _tokenStore = tokenStore ?? const SecureTokenStore();

  final SecureTokenStore _tokenStore;
  late final Dio _dio = createApiClient(
    tokenProvider: _tokenStore.getToken,
  );

  Future<List<ClaimRecord>> listClaims() async {
    final response = await _dio.get('/claims');
    final rows = response.data as List<dynamic>;
    return [
      for (final row in rows)
        _claimFromRow(Map<String, dynamic>.from(row as Map)),
    ];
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
        'rejection_summary':
            draft.unknownRejectionWording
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
          uploadedAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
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
      ),
    });
    final response = await _dio.post(
      '/claims/$claimId/documents',
      data: form,
    );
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
  }) =>
      _dio.delete('/claims/$claimId/documents/$documentId');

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

  Future<void> createEvent({
    required String claimId,
    required String title,
    required String detail,
  }) =>
      _dio.post(
        '/claims/$claimId/events',
        data: FormData.fromMap({'title': title, 'detail': detail}),
        options: Options(contentType: Headers.formUrlEncodedContentType),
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
          timestamp: DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        ),
    ];
  }

  ClaimRecord _claimFromRow(Map<String, dynamic> row) {
    final status = row['status'] == 'rejected'
        ? ClaimStatus.rejected
        : ClaimStatus.draft;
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
      rejectionReasonSummary:
          row['rejection_summary'] as String? ?? '',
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
      provenance: DataProvenance.extractedFact,
    );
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
