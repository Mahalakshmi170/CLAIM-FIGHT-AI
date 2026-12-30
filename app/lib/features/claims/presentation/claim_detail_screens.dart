import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../core/widgets/status_pill.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/domain/models.dart';

class ClaimReviewScreen extends ConsumerStatefulWidget {
  const ClaimReviewScreen({super.key});

  @override
  ConsumerState<ClaimReviewScreen> createState() => _ClaimReviewScreenState();
}

class _ClaimReviewScreenState extends ConsumerState<ClaimReviewScreen> {
  bool _creating = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final draft = ref.watch(newClaimDraftProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.newClaimRejection),
        ),
        title: Text(
          ta ? 'கோரிக்கை மதிப்பாய்வு' : 'Review & Confirm Claim Details',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ta ? 'உருவாக்குவதற்கு முன் விவரங்களைச் சரிபார்க்கவும்' : 'Verify every detail before creating the workspace',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    const ProvenanceBadge(
                      provenance: DataProvenance.userEntered,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _ReviewCard(
                  title: ta
                      ? '1. மருத்துவமனை & சிகிச்சை'
                      : '1. Hospital & Treatment',
                  onEdit: () => context.go(AppRoutes.newClaimInfo),
                  children: [
                    _ReviewField(
                      ta ? 'மருத்துவமனை' : 'Hospital',
                      draft.hospitalName,
                    ),
                    _ReviewField(
                      ta ? 'உறவு' : 'Relationship',
                      draft.patientRelationship,
                    ),
                    _ReviewField(
                      ta ? 'சிகிச்சை தேதிகள்' : 'Treatment dates',
                      draft.admissionDate == null || draft.dischargeDate == null
                          ? '-'
                          : AppFormatters.dateRange(
                              draft.admissionDate!,
                              draft.dischargeDate!,
                            ),
                    ),
                    _ReviewField(
                      ta ? 'கோரிய தொகை' : 'Claimed amount',
                      AppFormatters.currency(draft.claimedAmount),
                      mono: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ReviewCard(
                  title: ta ? '2. காப்பீட்டு பாலிசி' : '2. Insurance Policy',
                  onEdit: () => context.go(AppRoutes.newClaimPolicy),
                  children: [
                    _ReviewField(
                      ta ? 'காப்பீட்டாளர்' : 'Insurer',
                      draft.insurerName,
                    ),
                    _ReviewField(
                      ta ? 'பாலிசி எண்' : 'Policy number',
                      draft.policyNumber,
                      mono: true,
                    ),
                    _ReviewField(ta ? 'வகை' : 'Policy type', draft.policyType),
                    _ReviewField(
                      ta ? 'காப்பீட்டு தொகை' : 'Sum insured',
                      AppFormatters.currency(draft.sumInsured),
                      mono: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ReviewCard(
                  title: ta
                      ? '3. நிராகரிப்பு சுருக்கம்'
                      : '3. Rejection Summary',
                  onEdit: () => context.go(AppRoutes.newClaimRejection),
                  children: [
                    _ReviewField(
                      ta ? 'நிராகரிப்பு தேதி' : 'Rejection date',
                      draft.rejectionDate == null
                          ? '-'
                          : AppFormatters.date(draft.rejectionDate!),
                    ),
                    _ReviewField(
                      ta ? 'நிராகரித்த தொகை' : 'Rejected amount',
                      AppFormatters.currency(draft.rejectedAmount),
                      mono: true,
                    ),
                    _ReviewField(
                      ta ? 'கூறப்பட்ட காரணம்' : 'Stated reason',
                      draft.unknownRejectionWording
                          ? (ta
                                ? 'காரணம் கடிதத்தில் இருந்து பிரித்தெடுக்கப்படும்'
                                : 'To be extracted from the rejection letter')
                          : draft.rejectionReason,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.go(AppRoutes.newClaimRejection),
                      child: Text(ta ? 'பின்செல்' : 'Back'),
                    ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.error),
                      ),
                    ElevatedButton(
                      onPressed: _creating ? null : () => _createClaim(context),
                      child: _creating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              ta
                                  ? 'கோரிக்கை பணியகம் உருவாக்கு'
                                  : 'Create Claim Workspace',
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createClaim(BuildContext context) async {
    final router = GoRouter.of(context);
    final draft = ref.read(newClaimDraftProvider);
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final isMock = ref.read(useMockRepositoriesProvider);
      final claim = isMock
          ? _createMockClaim(draft)
          : await ref.read(apiClaimRepositoryProvider).createClaim(draft);
      if (isMock) {
        ref.read(createdClaimsProvider.notifier).add(claim);
      } else {
        ref.invalidate(claimsListProvider);
      }
      ref.read(activeClaimIdProvider.notifier).select(claim.id);
      if (!mounted) return;
      setState(() => _creating = false);
      router.go(AppRoutes.newClaimSuccess);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _claimCreationError(error);
        _creating = false;
      });
    }
  }

  ClaimRecord _createMockClaim(NewClaimDraft draft) {
    final timestamp = DateTime.now();
    final sequence = 125 + ref.read(createdClaimsProvider).length;
    final id = 'CFA-${timestamp.year}-${sequence.toString().padLeft(6, '0')}';
    return ClaimRecord(
      id: id,
      hospitalName: draft.hospitalName,
      insurerName: draft.insurerName,
      policyName: draft.policyName.isEmpty
          ? draft.policyType
          : draft.policyName,
      policyNumber: draft.policyNumber,
      admissionDate: draft.admissionDate ?? timestamp,
      dischargeDate: draft.dischargeDate ?? timestamp,
      rejectionDate: draft.rejectionDate,
      claimedAmount: draft.claimedAmount,
      approvedAmount: draft.approvedAmount,
      sumInsured: draft.sumInsured,
      status: draft.rejectionDate == null
          ? ClaimStatus.draft
          : ClaimStatus.rejected,
      rejectionReasonTitle: draft.rejectionReason.isEmpty
          ? 'Rejection details pending document extraction'
          : draft.rejectionReason,
      rejectionReasonSummary: draft.unknownRejectionWording
          ? 'Upload the rejection letter to extract and verify the exact wording.'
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

  String _claimCreationError(Exception error) {
    if (error is DioException) {
      final response = error.response?.data;
      if (response is Map && response['detail'] is String) {
        return response['detail'] as String;
      }
      return error.message ?? 'The backend could not create this claim.';
    }
    return 'The claim could not be created: $error';
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.onEdit,
    required this.children,
  });

  final String title;
  final VoidCallback onEdit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: onEdit,
                child: Text(
                  Localizations.localeOf(context).languageCode == 'ta'
                      ? 'தொகு'
                      : 'Edit',
                ),
              ),
            ],
          ),
          const Divider(),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final child in children) ...[
                      child,
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              }
              return Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  for (final child in children)
                    SizedBox(
                      width: (constraints.maxWidth - 24) / 2,
                      child: child,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReviewField extends StatelessWidget {
  const _ReviewField(this.label, this.value, {this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: mono
              ? const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                )
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class ClaimCreationSuccessScreen extends ConsumerWidget {
  const ClaimCreationSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final id = ref.watch(activeClaimIdProvider);
    final claimsAsync = ref.watch(claimsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.claims),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: AppCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.successContainer,
                    child: Icon(
                      Icons.check,
                      color: AppColors.success,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ta
                        ? 'கோரிக்கை பணியகம் உருவாக்கப்பட்டது'
                        : 'Claim Workspace Created',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(color: AppColors.primaryNavy),
                  ),
                  const SizedBox(height: 8),
                  if (id.isNotEmpty) ...[
                    Text(
                      id,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      ta
                          ? 'அடுத்து உங்கள் காப்பீட்டு மற்றும் நிராகரிப்பு ஆவணங்களைச் சேர்க்கவும்.'
                          : 'Next, upload your policy and rejection documents to start evidence organisation.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (claimsAsync.hasError) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Claim created, but the claim list could not be refreshed: '
                      '${claimsAsync.error}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => context.go(AppRoutes.claimDetail(id)),
                        child: Text(
                          ta
                              ? 'கோரிக்கை கண்ணோட்டம் திற'
                              : 'Open Claim Overview',
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.go(AppRoutes.docUploadCenter(id)),
                        icon: const Icon(Icons.upload_file_outlined),
                        label: Text(
                          ta ? 'ஆவணங்களைப் பதிவேற்று' : 'Upload Documents',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ClaimDetailScreen extends ConsumerStatefulWidget {
  const ClaimDetailScreen({required this.claimId, super.key});

  final String claimId;

  @override
  ConsumerState<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends ConsumerState<ClaimDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(activeClaimIdProvider.notifier).select(widget.claimId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final claimsAsync = ref.watch(claimsListProvider);
    final claim = claimsAsync.asData?.value
        .where((item) => item.id == widget.claimId)
        .firstOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTokens.maxContentWidth,
          ),
          child: claim == null
              ? AppCard(
                  child: Column(
                    children: [
                      if (claimsAsync.isLoading)
                        const CircularProgressIndicator()
                      else
                        const Icon(
                          Icons.folder_off_outlined,
                          size: 40,
                          color: AppColors.onSurfaceVariant,
                        ),
                      const SizedBox(height: 12),
                      Text(
                        claimsAsync.isLoading
                            ? (ta ? 'ஏற்றுகிறது...' : 'Loading claim...')
                            : claimsAsync.hasError
                            ? (ta
                                  ? 'கோரிக்கைகளை ஏற்ற முடியவில்லை'
                                  : 'Unable to load claims')
                            : (ta
                                  ? 'கோரிக்கை கிடைக்கவில்லை'
                                  : 'Claim not found'),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (claimsAsync.hasError) Text('${claimsAsync.error}'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => context.go(AppRoutes.claims),
                        child: Text(
                          ta
                              ? 'எனது கோரிக்கைகளுக்குச் செல்'
                              : 'Go to My Claims',
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageHeader(
                      title: claim.hospitalName,
                      subtitle: '${claim.insurerName} • ${claim.policyNumber}',
                      trailing: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ProvenanceBadge(provenance: claim.provenance),
                          StatusPill(
                            label: claim.status == ClaimStatus.rejected && ta
                                ? 'நிராகரிக்கப்பட்டது'
                                : claim.status == ClaimStatus.draft && ta
                                ? 'வரைவு'
                                : claim.status.displayLabel,
                            tone: switch (claim.status) {
                              ClaimStatus.rejected => StatusPillTone.error,
                              ClaimStatus.approved => StatusPillTone.success,
                              ClaimStatus.documentsPending ||
                              ClaimStatus.additionalInformationRequested =>
                                StatusPillTone.warning,
                              ClaimStatus.submitted ||
                              ClaimStatus.readyForSubmission ||
                              ClaimStatus.underReview ||
                              ClaimStatus.inReview => StatusPillTone.info,
                              _ => StatusPillTone.neutral,
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppCard(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final fields = [
                            _DetailMetric(
                              ta ? 'கோரிக்கைக் குறியீடு' : 'Claim ID',
                              claim.id,
                              mono: true,
                            ),
                            _DetailMetric(
                              ta ? 'கோரிய தொகை' : 'Claimed Amount',
                              AppFormatters.currency(claim.claimedAmount),
                            ),
                            _DetailMetric(
                              ta ? 'அனுமதித் தொகை' : 'Approved Amount',
                              AppFormatters.currency(claim.approvedAmount),
                            ),
                            _DetailMetric(
                              ta ? 'காப்பீட்டு தொகை' : 'Sum Insured',
                              AppFormatters.currency(claim.sumInsured),
                            ),
                          ];
                          final cols = constraints.maxWidth >= 900
                              ? 4
                              : (constraints.maxWidth >= 560 ? 2 : 1);
                          const gap = 16.0;
                          final width =
                              (constraints.maxWidth - gap * (cols - 1)) / cols;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final field in fields)
                                SizedBox(width: width, child: field),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ta ? 'நிராகரிப்பு சுருக்கம்' : 'Rejection Summary',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(claim.rejectionReasonSummary),
                          if (claim.citedClause != null) ...[
                            const SizedBox(height: 12),
                            ProvenanceBadge(
                              provenance: claim.citedClause!.provenance,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () =>
                              context.go(AppRoutes.docUploadCenter(claim.id)),
                          icon: const Icon(Icons.upload_file_outlined),
                          label: Text(ta ? 'ஆவணங்கள்' : 'Documents'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.go(AppRoutes.analysisOverview(claim.id)),
                          icon: const Icon(Icons.troubleshoot_outlined),
                          label: Text(
                            ta ? 'பகுப்பாய்வைப் பார்க்க' : 'View Analysis',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.go(AppRoutes.claimHistory(claim.id)),
                          icon: const Icon(Icons.history),
                          label: Text(ta ? 'கோரிக்கை வரலாறு' : 'Case History'),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric(this.label, this.value, {this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: mono
              ? const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                )
              : Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
