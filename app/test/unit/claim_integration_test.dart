import 'package:claim_fight_ai/features/shared/data/api_repositories.dart';
import 'package:claim_fight_ai/features/shared/data/mock_repository.dart';
import 'package:claim_fight_ai/features/shared/domain/models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('live claim list uses the API repository without demo claims', () async {
    final api = _FakeApiClaimRepository([_claim('backend-claim-47')]);
    final container = ProviderContainer(
      overrides: [apiClaimRepositoryProvider.overrideWith((ref) => api)],
    );
    addTearDown(container.dispose);

    final claims = await container.read(claimsListProvider.future);

    expect(claims.map((claim) => claim.id), ['backend-claim-47']);
    expect(container.read(claimFightRepositoryProvider), isNull);
  });

  test('selected backend claim ID is retained exactly', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(activeClaimIdProvider.notifier).select('backend-claim-9021');

    expect(container.read(activeClaimIdProvider), 'backend-claim-9021');
  });

  test('live active claim resolves the selected backend claim', () async {
    final first = _claim('backend-claim-47');
    final selected = _claim('backend-claim-9021');
    final container = ProviderContainer(
      overrides: [
        claimsListProvider.overrideWith((ref) async => [first, selected]),
      ],
    );
    addTearDown(container.dispose);

    await container.read(claimsListProvider.future);
    container.read(activeClaimIdProvider.notifier).select('backend-claim-9021');

    expect(container.read(activeClaimProvider)?.id, 'backend-claim-9021');
  });

  test('document upload uses the selected backend claim association', () async {
    String? requestedPath;
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requestedPath = options.path;
          handler.resolve(
            Response(
              requestOptions: options,
              data: {'id': 'document-16'},
              statusCode: 201,
            ),
          );
        },
      ),
    );
    final repository = ApiClaimRepository(dio: dio);

    final document = await repository.uploadDocument(
      claimId: 'backend-claim-9021',
      category: 'Claim Rejection Letter',
      fileName: 'rejection.pdf',
      bytes: [1, 2, 3],
    );

    expect(requestedPath, '/claims/backend-claim-9021/documents');
    expect(document.claimId, 'backend-claim-9021');
  });

  test(
    'analysis request parses document evidence and readiness response',
    () async {
      String? requestedPath;
      final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestedPath = options.path;
            handler.resolve(
              Response(
                requestOptions: options,
                data: _analysisResponse(),
                statusCode: 200,
              ),
            );
          },
        ),
      );

      final analysis = await ApiClaimRepository(dio: dio)
          .analyzeClaim('backend-claim-9021');

      expect(requestedPath, '/claims/backend-claim-9021/analysis');
      expect(analysis.analysisMode, 'deterministic_fallback');
      expect(analysis.documents.single.documentType, 'rejection_letter');
      expect(
        analysis.documents.single.facts.single.value,
        'Waiting period applies',
      );
      expect(analysis.readiness?.score, 32);
      expect(analysis.readiness?.toBreakdown().totalScore, 32);
    },
  );

  test('submission request allows a missing insurer reference', () async {
    String? requestedPath;
    Map<String, dynamic>? requestData;
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requestedPath = options.path;
          requestData = Map<String, dynamic>.from(options.data as Map);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'id': 'SUB-actual-record',
                'claim_id': 'backend-claim-9021',
                'submitted_at': '2026-12-29T10:00:00Z',
                'submission_method': 'Insurer portal',
                'insurer_name': 'Example TPA',
                'reference_number': null,
              },
            ),
          );
        },
      ),
    );

    final record = await ApiClaimRepository(dio: dio).recordSubmission(
      claimId: 'backend-claim-9021',
      submittedAt: DateTime.utc(2026, 12, 29, 10),
      submissionMethod: 'Insurer portal',
      insurerName: 'Example TPA',
    );

    expect(requestedPath, '/claims/backend-claim-9021/submissions');
    expect(requestData?['reference_number'], isNull);
    expect(record.reference, isNull);
    expect(record.insurerName, 'Example TPA');
  });

  test(
    'appeal drafts are listed and edits use the selected claim and draft IDs',
    () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: options.method == 'GET'
                    ? [
                        {
                          'id': 'appeal-4',
                          'content': 'A user-reviewed appeal draft.',
                          'updated_at': '2026-12-29T10:00:00Z',
                        },
                      ]
                    : {'id': 'appeal-4'},
              ),
            );
          },
        ),
      );
      final repository = ApiClaimRepository(dio: dio);

      final drafts = await repository.listAppeals('backend-claim-9021');
      await repository.updateAppeal(
        claimId: 'backend-claim-9021',
        appealId: 'appeal-4',
        content: 'Edited by the policyholder and saved.',
      );

      expect(drafts.single.id, 'appeal-4');
      expect(drafts.single.claimId, 'backend-claim-9021');
      expect(requests.map((request) => request.path), [
        '/claims/backend-claim-9021/appeals',
        '/claims/backend-claim-9021/appeals/appeal-4',
      ]);
      expect(
        (requests.last.data as Map<String, dynamic>)['content'],
        'Edited by the policyholder and saved.',
      );
    },
  );

  test('status updates send selected status and occurrence date', () async {
    String? requestedPath;
    Map<String, dynamic>? requestData;
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requestedPath = options.path;
          requestData = Map<String, dynamic>.from(options.data as Map);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'status': 'under_review'},
            ),
          );
        },
      ),
    );

    await ApiClaimRepository(dio: dio).updateClaimStatus(
      claimId: 'backend-claim-9021',
      status: ClaimStatus.underReview,
      description: 'Insurer portal shows a review in progress.',
      occurredAt: DateTime.utc(2026, 12, 29),
    );

    expect(requestedPath, '/claims/backend-claim-9021/status');
    expect(requestData?['status'], 'under_review');
    expect(requestData?['description'], contains('Insurer portal'));
    expect(requestData?['occurred_at'], '2026-12-29T00:00:00.000Z');
  });

  test('account preferences are loaded and saved through the API', () async {
    String? requestMethod;
    Map<String, dynamic>? requestData;
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requestMethod = options.method;
          if (options.data is Map) {
            requestData = Map<String, dynamic>.from(options.data as Map);
          }
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'email_notifications': false,
                'app_notifications': true,
                'language': 'ta',
              },
            ),
          );
        },
      ),
    );
    final repository = ApiAccountRepository(dio: dio);

    final fetched = await repository.getPreferences();
    final saved = await repository.updatePreferences(fetched);

    expect(fetched.emailNotifications, isFalse);
    expect(fetched.language, 'ta');
    expect(requestMethod, 'PUT');
    expect(requestData?['language'], 'ta');
    expect(saved.appNotifications, isTrue);
  });

  test(
    'notification repository exposes persisted read state and read route',
    () async {
      final requestedPaths = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'http://api.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestedPaths.add(options.path);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: options.method == 'GET'
                    ? [
                        {
                          'id': 'notification-3',
                          'claim_id': 'backend-claim-9021',
                          'title': 'Claim status updated',
                          'detail': 'User-recorded update.',
                          'created_at': '2026-12-29T10:00:00Z',
                          'is_read': false,
                        },
                      ]
                    : {'id': 'notification-3', 'is_read': true},
              ),
            );
          },
        ),
      );
      final repository = ApiClaimRepository(dio: dio);

      final notifications = await repository.listNotifications();
      await repository.markNotificationRead('notification-3');

      expect(notifications.single.isRead, isFalse);
      expect(notifications.single.claimId, 'backend-claim-9021');
      expect(requestedPaths, [
        '/notifications',
        '/notifications/notification-3/read',
      ]);
    },
  );
}

class _FakeApiClaimRepository extends ApiClaimRepository {
  _FakeApiClaimRepository(this.claims);

  final List<ClaimRecord> claims;

  @override
  Future<List<ClaimRecord>> listClaims() async => claims;
}

ClaimRecord _claim(String id) => ClaimRecord(
  id: id,
  hospitalName: 'Example Hospital',
  insurerName: 'Example Insurer',
  policyName: 'Example Plan',
  policyNumber: 'POL-47',
  admissionDate: DateTime(2025, 1, 1),
  dischargeDate: DateTime(2025, 1, 3),
  rejectionDate: DateTime(2025, 1, 10),
  claimedAmount: 120000,
  approvedAmount: 0,
  sumInsured: 500000,
  status: ClaimStatus.rejected,
  rejectionReasonTitle: 'Documents needed',
  rejectionReasonSummary: 'The insurer requested supporting records.',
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

Map<String, dynamic> _analysisResponse() => {
  'claim_id': 'backend-claim-9021',
  'analysis_mode': 'deterministic_fallback',
  'provider_status': 'unavailable',
  'requested_provider': 'demo',
  'notice': 'Deterministic fallback; not AI-generated.',
  'documents': [
    {
      'id': 'doc-1',
      'name': 'rejection.txt',
      'category': 'Claim Rejection Letter',
      'document_type': 'rejection_letter',
      'document_type_label': 'Rejection letter',
      'classification_basis': 'extracted_text',
      'classification_uncertain': false,
      'extraction_status': 'extracted',
      'text_available': true,
      'facts': [
        {
          'field': 'rejection_reason',
          'value': 'Waiting period applies',
          'excerpt': 'Rejection Reason: Waiting period applies',
          'document_id': 'doc-1',
          'document_name': 'rejection.txt',
          'verification_status': 'document_text_only',
        },
      ],
      'findings': [
        {
          'kind': 'rejection_reason',
          'summary': 'Rejection reason: Waiting period applies',
          'excerpt': 'Rejection Reason: Waiting period applies',
          'verification_status': 'document_text_only',
        },
      ],
      'missing_information': [],
      'policy_terms_found': false,
      'rejection_context_found': true,
    },
  ],
  'findings': [
    {
      'kind': 'rejection_reason',
      'summary': 'Rejection reason: Waiting period applies',
      'excerpt': 'Rejection Reason: Waiting period applies',
      'verification_status': 'document_text_only',
      'document_id': 'doc-1',
      'document_name': 'rejection.txt',
    },
  ],
  'conflicts': [],
  'missing_documents': [],
  'missing_information': [],
  'evidence_gaps': [],
  'recommendations': [],
  'readiness': {
    'label': 'Preparation Readiness, Not Chance of Approval',
    'score': 32,
    'max_score': 100,
    'factors': [
      _readinessFactor('document_completeness', 20, score: 12),
      _readinessFactor('policy_evidence', 20),
      _readinessFactor('rejection_clarity', 15),
      _readinessFactor('medical_evidence', 20, score: 20),
      _readinessFactor('missing_information', 15),
      _readinessFactor('inconsistencies', 10),
    ],
  },
};

Map<String, dynamic> _readinessFactor(
  String key,
  int maxScore, {
  int score = 0,
}) => {
  'key': key,
  'label': key,
  'score': score,
  'max_score': maxScore,
  'rationale': 'Test readiness factor.',
};
