/// Explicit provenance tags so the UI always distinguishes synthetic demo data,
/// facts extracted from documents, AI suggestions, and user-entered values.
enum DataProvenance {
  syntheticDemo,
  extractedFact,
  aiSuggestion,
  userEntered,
}

enum ClaimStatus {
  draft,
  rejected,
  inReview,
  closed,
}

enum DocumentStatus {
  uploaded,
  missing,
  optional,
  recommended,
  processing,
}

enum ReadinessBand {
  readyForReview,
  moreEvidenceNeeded,
  incomplete,
}

/// Exact 100-point preparation completeness rubric.
/// Measures document & evidence completeness ONLY — never approval probability.
class ReadinessBreakdown {
  const ReadinessBreakdown({
    required this.documentCompleteness,
    required this.policyEvidence,
    required this.rejectionClarity,
    required this.medicalEvidence,
    required this.missingInfoAssessment,
    required this.inconsistencyAssessment,
  });

  final int documentCompleteness; // max 20
  final int policyEvidence; // max 20
  final int rejectionClarity; // max 15
  final int medicalEvidence; // max 20
  final int missingInfoAssessment; // max 15
  final int inconsistencyAssessment; // max 10

  int get totalScore =>
      documentCompleteness +
      policyEvidence +
      rejectionClarity +
      medicalEvidence +
      missingInfoAssessment +
      inconsistencyAssessment;

  ReadinessBand get band {
    if (totalScore >= 80) return ReadinessBand.readyForReview;
    if (totalScore >= 50) return ReadinessBand.moreEvidenceNeeded;
    return ReadinessBand.incomplete;
  }
}

class ClaimDocumentItem {
  const ClaimDocumentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.status,
    required this.isCore,
    required this.fileCount,
    this.pageCount,
    this.provenance = DataProvenance.syntheticDemo,
    this.extractedTextPreview,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final DocumentStatus status;
  final bool isCore;
  final int fileCount;
  final int? pageCount;
  final DataProvenance provenance;
  final String? extractedTextPreview;
}

class PolicyClauseRef {
  const PolicyClauseRef({
    required this.clauseNumber,
    required this.title,
    required this.pageNumber,
    required this.excerpt,
    required this.sourceDocumentName,
    required this.provenance,
  });

  final String clauseNumber;
  final String title;
  final int pageNumber;
  final String excerpt;
  final String sourceDocumentName;
  final DataProvenance provenance;
}

class ClaimRecord {
  const ClaimRecord({
    required this.id,
    required this.hospitalName,
    required this.insurerName,
    required this.policyName,
    required this.policyNumber,
    required this.admissionDate,
    required this.dischargeDate,
    required this.rejectionDate,
    required this.claimedAmount,
    required this.approvedAmount,
    required this.sumInsured,
    required this.status,
    required this.rejectionReasonTitle,
    required this.rejectionReasonSummary,
    required this.readiness,
    required this.citedClause,
    required this.documents,
    this.provenance = DataProvenance.syntheticDemo,
  });

  final String id;
  final String hospitalName;
  final String insurerName;
  final String policyName;
  final String policyNumber;
  final DateTime admissionDate;
  final DateTime dischargeDate;
  final DateTime? rejectionDate;
  final int claimedAmount;
  final int approvedAmount;
  final int sumInsured;
  final ClaimStatus status;
  final String rejectionReasonTitle;
  final String rejectionReasonSummary;
  final ReadinessBreakdown readiness;
  final PolicyClauseRef? citedClause;
  final List<ClaimDocumentItem> documents;
  final DataProvenance provenance;

  int get coreDocumentsCount => documents.where((d) => d.isCore).length;

  int get coreUploadedCount => documents
      .where((d) => d.isCore && d.status == DocumentStatus.uploaded)
      .length;

  int get missingDocumentsCount =>
      documents.where((d) => d.status == DocumentStatus.missing).length;
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.cityState,
    required this.initials,
    required this.isDemoUser,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String cityState;
  final String initials;
  final bool isDemoUser;
}

enum UploadedDocumentStatus { uploaded, processing, validated, missing }

class ClaimDocumentRecord {
  const ClaimDocumentRecord({
    required this.id,
    required this.claimId,
    required this.name,
    required this.category,
    required this.sizeBytes,
    required this.status,
    required this.uploadedAt,
  });

  final String id;
  final String claimId;
  final String name;
  final String category;
  final int sizeBytes;
  final UploadedDocumentStatus status;
  final DateTime uploadedAt;

  ClaimDocumentRecord copyWith({UploadedDocumentStatus? status}) =>
      ClaimDocumentRecord(
        id: id,
        claimId: claimId,
        name: name,
        category: category,
        sizeBytes: sizeBytes,
        status: status ?? this.status,
        uploadedAt: uploadedAt,
      );
}

class ClaimEventRecord {
  const ClaimEventRecord({
    required this.id,
    required this.claimId,
    required this.title,
    required this.detail,
    required this.timestamp,
  });

  final String id;
  final String claimId;
  final String title;
  final String detail;
  final DateTime timestamp;
}

class AppealDraftRecord {
  const AppealDraftRecord({
    required this.id,
    required this.claimId,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  final String id;
  final String claimId;
  final String title;
  final String content;
  final DateTime updatedAt;
}

class SubmissionRecord {
  const SubmissionRecord({
    required this.id,
    required this.claimId,
    required this.channel,
    required this.reference,
    required this.submittedAt,
  });

  final String id;
  final String claimId;
  final String channel;
  final String reference;
  final DateTime submittedAt;
}

class NewClaimDraft {
  NewClaimDraft();

  String patientRelationship = 'Self';
  String hospitalName = '';
  DateTime? admissionDate;
  DateTime? dischargeDate;
  int claimedAmount = 0;
  int approvedAmount = 0;
  String insurerName = '';
  String policyName = '';
  String policyNumber = '';
  String policyHolderName = '';
  String policyType = '';
  int sumInsured = 0;
  DateTime? rejectionDate;
  int rejectedAmount = 0;
  String rejectionReason = '';
  String insurerReference = '';
  bool unknownRejectionWording = false;

  void clear() {
    patientRelationship = 'Self';
    hospitalName = '';
    admissionDate = null;
    dischargeDate = null;
    claimedAmount = 0;
    approvedAmount = 0;
    insurerName = '';
    policyName = '';
    policyNumber = '';
    policyHolderName = '';
    policyType = '';
    sumInsured = 0;
    rejectionDate = null;
    rejectedAmount = 0;
    rejectionReason = '';
    insurerReference = '';
    unknownRejectionWording = false;
  }
}

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestampLabel,
    required this.isRead,
    required this.provenance,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timestampLabel;
  final bool isRead;
  final DataProvenance provenance;
}
