/// Explicit provenance tags so the UI always distinguishes synthetic demo data,
/// facts extracted from documents, AI suggestions, and user-entered values.
enum DataProvenance { syntheticDemo, extractedFact, aiSuggestion, userEntered }

enum ClaimStatus {
  draft,
  documentsPending,
  readyForSubmission,
  submitted,
  underReview,
  additionalInformationRequested,
  approved,
  partiallyApproved,
  rejected,
  inReview,
  closed,
  unknown,
}

extension ClaimStatusPresentation on ClaimStatus {
  String get apiValue => switch (this) {
    ClaimStatus.draft => 'draft',
    ClaimStatus.documentsPending => 'documents_pending',
    ClaimStatus.readyForSubmission => 'ready_for_submission',
    ClaimStatus.submitted => 'submitted',
    ClaimStatus.underReview || ClaimStatus.inReview => 'under_review',
    ClaimStatus.additionalInformationRequested =>
      'additional_information_requested',
    ClaimStatus.approved => 'approved',
    ClaimStatus.partiallyApproved => 'partially_approved',
    ClaimStatus.rejected => 'rejected',
    ClaimStatus.closed => 'closed',
    ClaimStatus.unknown => 'unknown',
  };

  String get displayLabel => switch (this) {
    ClaimStatus.draft => 'Draft',
    ClaimStatus.documentsPending => 'Documents Pending',
    ClaimStatus.readyForSubmission => 'Ready for Submission',
    ClaimStatus.submitted => 'Submitted',
    ClaimStatus.underReview || ClaimStatus.inReview => 'Under Review',
    ClaimStatus.additionalInformationRequested =>
      'Additional Information Requested',
    ClaimStatus.approved => 'Approved',
    ClaimStatus.partiallyApproved => 'Partially Approved',
    ClaimStatus.rejected => 'Rejected',
    ClaimStatus.closed => 'Closed',
    ClaimStatus.unknown => 'Unknown',
  };
}

ClaimStatus claimStatusFromApi(String value) => switch (value) {
  'draft' => ClaimStatus.draft,
  'documents_pending' => ClaimStatus.documentsPending,
  'ready_for_submission' => ClaimStatus.readyForSubmission,
  'submitted' => ClaimStatus.submitted,
  'under_review' => ClaimStatus.underReview,
  'additional_information_requested' =>
    ClaimStatus.additionalInformationRequested,
  'approved' => ClaimStatus.approved,
  'partially_approved' => ClaimStatus.partiallyApproved,
  'rejected' => ClaimStatus.rejected,
  'closed' => ClaimStatus.closed,
  _ => ClaimStatus.unknown,
};

enum DocumentStatus { uploaded, missing, optional, recommended, processing }

enum ReadinessBand { readyForReview, moreEvidenceNeeded, incomplete }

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
    this.eventType = 'activity',
    this.status,
  });

  final String id;
  final String claimId;
  final String title;
  final String detail;
  final DateTime timestamp;
  final String eventType;
  final ClaimStatus? status;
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

class GeneratedAppeal {
  const GeneratedAppeal({
    required this.id,
    required this.content,
    required this.conflicts,
    required this.missingInformation,
  });

  final String id;
  final String content;
  final List<Map<String, dynamic>> conflicts;
  final List<String> missingInformation;
}

class SubmissionRecord {
  const SubmissionRecord({
    required this.id,
    required this.claimId,
    required this.channel,
    required this.insurerName,
    required this.reference,
    required this.submittedAt,
  });

  final String id;
  final String claimId;
  final String channel;
  final String insurerName;
  final String? reference;
  final DateTime submittedAt;
}

class AccountPreferences {
  const AccountPreferences({
    required this.emailNotifications,
    required this.appNotifications,
    required this.language,
  });

  const AccountPreferences.defaults()
    : emailNotifications = true,
      appNotifications = true,
      language = 'en';

  final bool emailNotifications;
  final bool appNotifications;
  final String language;

  AccountPreferences copyWith({
    bool? emailNotifications,
    bool? appNotifications,
    String? language,
  }) => AccountPreferences(
    emailNotifications: emailNotifications ?? this.emailNotifications,
    appNotifications: appNotifications ?? this.appNotifications,
    language: language ?? this.language,
  );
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
    this.claimId,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timestampLabel;
  final bool isRead;
  final DataProvenance provenance;
  final String? claimId;
}
