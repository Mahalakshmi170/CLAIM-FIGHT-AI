import '../../features/shared/domain/models.dart';

/// Single canonical synthetic DEMO DATA fixture used across ALL screens
/// so every claim ID, date, readiness score, document count, and clause
/// citation stays 100% consistent.
///
/// IMPORTANT: Every record here is explicitly fictional synthetic data.
/// Section 5.3.2 exists verbatim ONLY inside the synthetic demo policy
/// excerpt defined below — it is never represented as a real insurer clause.
abstract final class DemoSeedData {
  static const UserProfile demoUser = UserProfile(
    id: 'USR-DEMO-4481',
    fullName: 'Arun Kumar',
    email: 'arun.kumar@example.in',
    phone: '+91 98401 23456',
    cityState: 'Chennai, Tamil Nadu',
    initials: 'AK',
    isDemoUser: true,
  );

  static const PolicyClauseRef syntheticSection532 = PolicyClauseRef(
    clauseNumber: 'Section 5.3.2',
    title: 'Claim Deficiency Cure Window (Synthetic Demo Policy)',
    pageNumber: 14,
    sourceDocumentName: 'Apex_Health_Care_Plus_DEMO_Policy.pdf',
    provenance: DataProvenance.syntheticDemo,
    excerpt:
        '[SYNTHETIC DEMO POLICY — PAGE 14] Section 5.3.2: Where a claim submission '
        'lacks a supporting inpatient document (such as a signed Discharge Summary), '
        'the insurer shall notify the policyholder of the specific deficiency and '
        'provide a 15-day cure window to submit the missing document before issuing '
        'final repudiation.',
  );

  /// Exact readiness rubric breakdown: 14 + 20 + 15 + 10 + 4 + 5 = 68 / 100.
  static const ReadinessBreakdown primaryClaimReadiness = ReadinessBreakdown(
    documentCompleteness: 14, // Policy (7) + Rejection (7); Discharge Summary missing (0/6)
    policyEvidence: 20, // Indexed (8) + Section 5.3.2 page ref retrieved (12)
    rejectionClarity: 15, // Extracted (8) + User confirmed (7)
    medicalEvidence: 10, // Discharge Summary missing (0/10); Bill & Report matched (10/10)
    missingInfoAssessment: 4, // Partial checklist accounted for
    inconsistencyAssessment: 5, // Comparison run (5/5); user review pending (0/5)
  );

  static final List<ClaimDocumentItem> primaryDocuments = [
    const ClaimDocumentItem(
      id: 'DOC-DEMO-001',
      title: 'Health Insurance Policy PDF',
      category: 'Policy',
      description: 'Synthetic policy schedule, terms, waiting periods, and Section 5.3.2.',
      status: DocumentStatus.uploaded,
      isCore: true,
      fileCount: 1,
      pageCount: 18,
      extractedTextPreview:
          'Policy No: POL-DEMO-2026-8841 | Sum Insured: ₹5,00,000 | Section 5.3.2 on Page 14.',
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-002',
      title: 'Claim Rejection Letter',
      category: 'Rejection Letter',
      description: 'Synthetic repudiation notice citing incomplete documentation.',
      status: DocumentStatus.uploaded,
      isCore: true,
      fileCount: 1,
      pageCount: 2,
      extractedTextPreview:
          'Claim ID: CFA-2026-000123 | Date: 14 Mar 2026 | Reason: Missing signed Discharge Summary.',
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-003',
      title: 'Hospital Final Bill',
      category: 'Billing',
      description: 'Synthetic itemized hospital billing statement totaling ₹2,00,000.',
      status: DocumentStatus.uploaded,
      isCore: true,
      fileCount: 1,
      pageCount: 4,
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-004',
      title: 'Medical Report',
      category: 'Medical',
      description: 'Synthetic consultation notes and inpatient clinical summary.',
      status: DocumentStatus.uploaded,
      isCore: true,
      fileCount: 1,
      pageCount: 3,
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-005',
      title: 'Discharge Summary',
      category: 'Medical',
      description: 'Signed inpatient discharge summary with admission, diagnosis, and treatment.',
      status: DocumentStatus.missing,
      isCore: true,
      fileCount: 0,
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-006',
      title: 'Claim Submission Form',
      category: 'Claim Form',
      description: 'Signed synthetic claim form Part A/B and acknowledgement.',
      status: DocumentStatus.uploaded,
      isCore: true,
      fileCount: 1,
      pageCount: 2,
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-007',
      title: 'Prescription',
      category: 'Pharmacy',
      description: 'Treating doctor prescriptions and pharmacy medicine orders.',
      status: DocumentStatus.optional,
      isCore: false,
      fileCount: 0,
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-008',
      title: 'Diagnostic Reports',
      category: 'Diagnostics',
      description: 'Lab blood tests, X-ray, MRI, CT, or ECG reports supporting diagnosis.',
      status: DocumentStatus.recommended,
      isCore: false,
      fileCount: 0,
    ),
    const ClaimDocumentItem(
      id: 'DOC-DEMO-009',
      title: 'Other Supporting Records',
      category: 'Other',
      description: 'Doctor clarification letter, email threads, or KYC copies.',
      status: DocumentStatus.optional,
      isCore: false,
      fileCount: 0,
    ),
  ];

  static final ClaimRecord primaryClaim = ClaimRecord(
    id: 'CFA-2026-000123',
    hospitalName: 'Sunrise Multispeciality Hospital (Demo)',
    insurerName: 'Apex Health Insurance Co. Ltd. (Demo Entity)',
    policyName: 'Apex Health Care Plus (Demo)',
    policyNumber: 'POL-DEMO-2026-8841',
    admissionDate: DateTime(2026, 3, 10),
    dischargeDate: DateTime(2026, 3, 14),
    rejectionDate: DateTime(2026, 3, 14),
    claimedAmount: 200000,
    approvedAmount: 0,
    sumInsured: 500000,
    status: ClaimStatus.rejected,
    rejectionReasonTitle: 'Incomplete medical documentation',
    rejectionReasonSummary:
        'Signed inpatient Discharge Summary has not yet been uploaded. '
        'Synthetic demo policy Section 5.3.2 (Page 14) notes a 15-day cure window.',
    readiness: primaryClaimReadiness,
    citedClause: syntheticSection532,
    documents: primaryDocuments,
  );

  static final ClaimRecord draftClaim = ClaimRecord(
    id: 'CFA-2026-000124',
    hospitalName: 'City Care Hospital (Demo)',
    insurerName: 'Apex Health Insurance Co. Ltd. (Demo Entity)',
    policyName: 'Apex Health Care Plus (Demo)',
    policyNumber: 'POL-DEMO-2026-8841',
    admissionDate: DateTime(2026, 2, 20),
    dischargeDate: DateTime(2026, 2, 22),
    rejectionDate: null,
    claimedAmount: 65000,
    approvedAmount: 0,
    sumInsured: 500000,
    status: ClaimStatus.draft,
    rejectionReasonTitle: 'Draft claim — details pending',
    rejectionReasonSummary: 'Upload policy and rejection letter to begin analysis.',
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
  );

  static final List<ClaimRecord> demoClaims = [primaryClaim, draftClaim];

  static const List<AppNotificationItem> demoNotifications = [
    AppNotificationItem(
      id: 'NTF-001',
      title: 'Policy clause indexed (Page 14)',
      subtitle: 'Synthetic Demo Policy Section 5.3.2 linked to CFA-2026-000123.',
      timestampLabel: 'Today, 09:05 AM',
      isRead: false,
      provenance: DataProvenance.syntheticDemo,
    ),
    AppNotificationItem(
      id: 'NTF-002',
      title: 'Missing document flagged: Discharge Summary',
      subtitle: 'Upload the signed Discharge Summary to raise readiness above 68/100.',
      timestampLabel: 'Yesterday, 06:40 PM',
      isRead: false,
      provenance: DataProvenance.syntheticDemo,
    ),
    AppNotificationItem(
      id: 'NTF-003',
      title: 'Rejection letter uploaded',
      subtitle: 'CFA-2026-000123 rejection date recorded as 14 Mar 2026.',
      timestampLabel: '14 Mar 2026, 04:15 PM',
      isRead: false,
      provenance: DataProvenance.syntheticDemo,
    ),
  ];
}
