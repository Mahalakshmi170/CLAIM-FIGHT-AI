import 'models.dart';

class ClaimAnalysisRecord {
  const ClaimAnalysisRecord({
    required this.claimId,
    required this.analysisMode,
    required this.providerStatus,
    required this.requestedProvider,
    required this.notice,
    required this.documents,
    required this.findings,
    required this.conflicts,
    required this.missingDocuments,
    required this.missingInformation,
    required this.evidenceGaps,
    required this.recommendations,
    required this.readiness,
    this.isDemo = false,
  });

  factory ClaimAnalysisRecord.fromJson(Map<String, dynamic> json) {
    return ClaimAnalysisRecord(
      claimId: _requiredString(json, 'claim_id'),
      analysisMode: _requiredString(json, 'analysis_mode'),
      providerStatus: _requiredString(json, 'provider_status'),
      requestedProvider: _requiredString(json, 'requested_provider'),
      notice: _requiredString(json, 'notice'),
      documents: _objectList(
        json,
        'documents',
      ).map(AnalysisDocumentRecord.fromJson).toList(),
      findings: _objectList(
        json,
        'findings',
      ).map(AnalysisFindingRecord.fromJson).toList(),
      conflicts: _objectList(
        json,
        'conflicts',
      ).map(AnalysisConflictRecord.fromJson).toList(),
      missingDocuments: _stringList(json, 'missing_documents'),
      missingInformation: _stringList(json, 'missing_information'),
      evidenceGaps: _stringList(json, 'evidence_gaps'),
      recommendations: _stringList(json, 'recommendations'),
      readiness: ReadinessAssessmentRecord.fromJson(
        _requiredObject(json, 'readiness'),
      ),
    );
  }

  factory ClaimAnalysisRecord.demo(String claimId) => ClaimAnalysisRecord(
    claimId: claimId,
    analysisMode: 'demo',
    providerStatus: 'demo',
    requestedProvider: 'none',
    notice: 'Demo mode is active. No real uploaded document text was analyzed.',
    documents: const [],
    findings: const [],
    conflicts: const [],
    missingDocuments: const [],
    missingInformation: const [],
    evidenceGaps: const [],
    recommendations: const [],
    readiness: null,
    isDemo: true,
  );

  final String claimId;
  final String analysisMode;
  final String providerStatus;
  final String requestedProvider;
  final String notice;
  final List<AnalysisDocumentRecord> documents;
  final List<AnalysisFindingRecord> findings;
  final List<AnalysisConflictRecord> conflicts;
  final List<String> missingDocuments;
  final List<String> missingInformation;
  final List<String> evidenceGaps;
  final List<String> recommendations;
  final ReadinessAssessmentRecord? readiness;
  final bool isDemo;
}

class AnalysisDocumentRecord {
  const AnalysisDocumentRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.documentType,
    required this.documentTypeLabel,
    required this.classificationBasis,
    required this.classificationUncertain,
    required this.extractionStatus,
    required this.textAvailable,
    required this.facts,
    required this.findings,
    required this.missingInformation,
  });

  factory AnalysisDocumentRecord.fromJson(
    Map<String, dynamic> json,
  ) => AnalysisDocumentRecord(
    id: _requiredString(json, 'id'),
    name: _requiredString(json, 'name'),
    category: _requiredString(json, 'category'),
    documentType: _requiredString(json, 'document_type'),
    documentTypeLabel: _requiredString(json, 'document_type_label'),
    classificationBasis: _requiredString(json, 'classification_basis'),
    classificationUncertain: _requiredBool(json, 'classification_uncertain'),
    extractionStatus: _requiredString(json, 'extraction_status'),
    textAvailable: _requiredBool(json, 'text_available'),
    facts: _objectList(json, 'facts').map(AnalysisFactRecord.fromJson).toList(),
    findings: _objectList(
      json,
      'findings',
    ).map(AnalysisFindingRecord.fromJson).toList(),
    missingInformation: _stringList(json, 'missing_information'),
  );

  final String id;
  final String name;
  final String category;
  final String documentType;
  final String documentTypeLabel;
  final String classificationBasis;
  final bool classificationUncertain;
  final String extractionStatus;
  final bool textAvailable;
  final List<AnalysisFactRecord> facts;
  final List<AnalysisFindingRecord> findings;
  final List<String> missingInformation;
}

class AnalysisFactRecord {
  const AnalysisFactRecord({
    required this.field,
    required this.value,
    required this.excerpt,
    required this.documentId,
    required this.documentName,
    required this.verificationStatus,
  });

  factory AnalysisFactRecord.fromJson(Map<String, dynamic> json) =>
      AnalysisFactRecord(
        field: _requiredString(json, 'field'),
        value: _requiredString(json, 'value'),
        excerpt: _requiredString(json, 'excerpt'),
        documentId: _requiredString(json, 'document_id'),
        documentName: _requiredString(json, 'document_name'),
        verificationStatus: _requiredString(json, 'verification_status'),
      );

  final String field;
  final String value;
  final String excerpt;
  final String documentId;
  final String documentName;
  final String verificationStatus;
}

class AnalysisFindingRecord {
  const AnalysisFindingRecord({
    required this.kind,
    required this.summary,
    required this.excerpt,
    required this.verificationStatus,
    this.documentId,
    this.documentName,
  });

  factory AnalysisFindingRecord.fromJson(Map<String, dynamic> json) =>
      AnalysisFindingRecord(
        kind: _requiredString(json, 'kind'),
        summary: _requiredString(json, 'summary'),
        excerpt: _optionalString(json, 'excerpt'),
        verificationStatus: _requiredString(json, 'verification_status'),
        documentId: _optionalString(json, 'document_id'),
        documentName: _optionalString(json, 'document_name'),
      );

  final String kind;
  final String summary;
  final String? excerpt;
  final String verificationStatus;
  final String? documentId;
  final String? documentName;
}

class AnalysisConflictRecord {
  const AnalysisConflictRecord({
    required this.field,
    required this.claimRecordValue,
    required this.values,
  });

  factory AnalysisConflictRecord.fromJson(Map<String, dynamic> json) =>
      AnalysisConflictRecord(
        field: _requiredString(json, 'field'),
        claimRecordValue: _optionalString(json, 'claim_record_value'),
        values: _objectList(
          json,
          'values',
        ).map(AnalysisConflictValue.fromJson).toList(),
      );

  final String field;
  final String? claimRecordValue;
  final List<AnalysisConflictValue> values;
}

class AnalysisConflictValue {
  const AnalysisConflictValue({
    required this.value,
    required this.documentId,
    required this.documentName,
    required this.excerpt,
  });

  factory AnalysisConflictValue.fromJson(Map<String, dynamic> json) =>
      AnalysisConflictValue(
        value: _requiredString(json, 'value'),
        documentId: _requiredString(json, 'document_id'),
        documentName: _requiredString(json, 'document_name'),
        excerpt: _requiredString(json, 'excerpt'),
      );

  final String value;
  final String documentId;
  final String documentName;
  final String excerpt;
}

class ReadinessAssessmentRecord {
  const ReadinessAssessmentRecord({
    required this.label,
    required this.score,
    required this.maxScore,
    required this.factors,
  });

  factory ReadinessAssessmentRecord.fromJson(Map<String, dynamic> json) =>
      ReadinessAssessmentRecord(
        label: _requiredString(json, 'label'),
        score: _requiredInt(json, 'score'),
        maxScore: _requiredInt(json, 'max_score'),
        factors: _objectList(
          json,
          'factors',
        ).map(ReadinessFactorRecord.fromJson).toList(),
      );

  final String label;
  final int score;
  final int maxScore;
  final List<ReadinessFactorRecord> factors;

  ReadinessBreakdown toBreakdown() {
    int scoreFor(String key) {
      return factors.firstWhere((factor) => factor.key == key).score;
    }

    return ReadinessBreakdown(
      documentCompleteness: scoreFor('document_completeness'),
      policyEvidence: scoreFor('policy_evidence'),
      rejectionClarity: scoreFor('rejection_clarity'),
      medicalEvidence: scoreFor('medical_evidence'),
      missingInfoAssessment: scoreFor('missing_information'),
      inconsistencyAssessment: scoreFor('inconsistencies'),
    );
  }
}

class ReadinessFactorRecord {
  const ReadinessFactorRecord({
    required this.key,
    required this.label,
    required this.score,
    required this.maxScore,
    required this.rationale,
  });

  factory ReadinessFactorRecord.fromJson(Map<String, dynamic> json) =>
      ReadinessFactorRecord(
        key: _requiredString(json, 'key'),
        label: _requiredString(json, 'label'),
        score: _requiredInt(json, 'score'),
        maxScore: _requiredInt(json, 'max_score'),
        rationale: _requiredString(json, 'rationale'),
      );

  final String key;
  final String label;
  final int score;
  final int maxScore;
  final String rationale;
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Analysis response field "$key" must be a string.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null || value is String) return value as String?;
  throw FormatException(
    'Analysis response field "$key" must be a string or null.',
  );
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Analysis response field "$key" must be numeric.');
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('Analysis response field "$key" must be a boolean.');
}

Map<String, dynamic> _requiredObject(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Analysis response field "$key" must be an object.');
}

List<Map<String, dynamic>> _objectList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is List) {
    return value.map((item) {
      if (item is Map) return Map<String, dynamic>.from(item);
      throw FormatException(
        'Analysis response entries in "$key" must be objects.',
      );
    }).toList();
  }
  throw FormatException('Analysis response field "$key" must be a list.');
}

List<String> _stringList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is List && value.every((item) => item is String)) {
    return value.cast<String>();
  }
  throw FormatException(
    'Analysis response field "$key" must be a string list.',
  );
}
