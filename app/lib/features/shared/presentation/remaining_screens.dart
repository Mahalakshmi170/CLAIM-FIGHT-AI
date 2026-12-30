import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/readiness_progress_bar.dart';
import '../../../core/widgets/status_pill.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/domain/claim_analysis_models.dart';
import '../../shared/domain/models.dart';

class FeatureScreen extends ConsumerWidget {
  const FeatureScreen({
    super.key,
    required this.screenId,
    required this.title,
    required this.module,
    required this.claimId,
  });

  final String screenId;
  final String title;
  final String module;
  final String claimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? _tamilTitle(title) : title,
                subtitle:
                    '$module • ${ta ? 'உயர்த்திய பணிப்பகுதி' : 'Connected claim workflow'}',
                trailing: StatusPill(
                  label: screenId,
                  tone: StatusPillTone.info,
                ),
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FeatureRow(
                      icon: Icons.verified_outlined,
                      title: ta
                          ? 'சரிபார்க்கப்பட்ட தகவல்'
                          : 'Verified information',
                      value: ta
                          ? 'சரிபார்க்கப்பட்ட ஆதாரம் மட்டுமே இங்கு காட்டப்படுகிறது.'
                          : 'Only information supported by uploaded documents is shown.',
                    ),
                    const Divider(height: 24),
                    _FeatureRow(
                      icon: Icons.help_outline,
                      title: ta ? 'தகவல் தேவை' : 'Information needed',
                      value: ta
                          ? 'இந்த கூறுடன் தொடர்புடைய தகவல்கள் இன்னும் முழுமையடையவில்லை.'
                          : 'The exact evidence or field needed for this section has not been confirmed.',
                    ),
                    const Divider(height: 24),
                    _FeatureRow(
                      icon: Icons.description_outlined,
                      title: ta ? 'ஆதார அடித்தளம்' : 'Evidence basis',
                      value: ta
                          ? 'உள்வரும் தகவல்களுடன் பக்க-நிலை ஆதாரம் இணைக்கப்படும்.'
                          : 'Incoming data is linked to document, page and extraction provenance.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go(AppRoutes.claimDetail(claimId)),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(ta ? 'கோரிக்கை கண்ணோட்டம்' : 'Claim overview'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.go(AppRoutes.claims),
                    icon: const Icon(Icons.folder_outlined),
                    label: Text(ta ? 'எனது கோரிக்கைகள்' : 'My Claims'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _tamilTitle(String value) => value;
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.secondaryBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}

class ClaimHistoryScreen extends ConsumerWidget {
  const ClaimHistoryScreen({required this.claimId, super.key});
  final String claimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final events = ref
        .watch(claimEventsProvider)
        .where((event) => event.claimId == claimId)
        .toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'கோரிக்கை வரலாறு' : 'Claim Case History',
                subtitle: claimId,
                trailing: StatusPill(label: 'S21', tone: StatusPillTone.info),
              ),
              const SizedBox(height: 16),
              if (events.isEmpty)
                AppCard(
                  child: Text(
                    ta ? 'இன்னும் நடவடிக்கைகள் இல்லை.' : 'No case history yet.',
                  ),
                )
              else
                for (final event in events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.history,
                            color: AppColors.secondaryBlue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(event.detail),
                                const SizedBox(height: 6),
                                Text(
                                  AppFormatters.date(event.timestamp),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class DocumentWorkspaceScreen extends ConsumerStatefulWidget {
  const DocumentWorkspaceScreen({
    required this.claimId,
    required this.screenId,
    required this.title,
    super.key,
  });

  final String claimId;
  final String screenId;
  final String title;

  @override
  ConsumerState<DocumentWorkspaceScreen> createState() =>
      _DocumentWorkspaceScreenState();
}

class _DocumentWorkspaceScreenState
    extends ConsumerState<DocumentWorkspaceScreen> {
  bool _loading = false;
  String? _error;
  String _category = 'Health Insurance Policy';

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    if (ref.read(useMockRepositoriesProvider)) return;
    try {
      final documents = await ref
          .read(apiClaimRepositoryProvider)
          .listDocuments(widget.claimId);
      if (!mounted) return;
      ref
          .read(claimDocumentsProvider.notifier)
          .replaceForClaim(widget.claimId, documents);
    } on DioException catch (error) {
      if (mounted) setState(() => _error = _apiError(error));
    } on Exception catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _pick() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'txt', 'jpg', 'jpeg', 'png'],
      );
      if (file == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final size = await file.length();
      if (size == null || size > 15 * 1024 * 1024) {
        if (mounted) {
          setState(() {
            _error = size == null
                ? 'The file size could not be verified.'
                : 'File exceeds the 15 MB limit.';
            _loading = false;
          });
        }
        return;
      }
      final bytes = await file.readAsBytes();
      final document = ref.read(useMockRepositoriesProvider)
          ? ClaimDocumentRecord(
              id: 'DOC-MOCK-${DateTime.now().microsecondsSinceEpoch}',
              claimId: widget.claimId,
              name: file.name,
              category: _category,
              sizeBytes: bytes.length,
              status: UploadedDocumentStatus.uploaded,
              uploadedAt: DateTime.now(),
            )
          : await ref
                .read(apiClaimRepositoryProvider)
                .uploadDocument(
                  claimId: widget.claimId,
                  category: _category,
                  fileName: file.name,
                  bytes: bytes,
                );
      if (!mounted) return;
      ref.read(claimDocumentsProvider.notifier).add(document);
      if (!ref.read(useMockRepositoriesProvider)) {
        ref.invalidate(claimsListProvider);
        ref.invalidate(claimAnalysisProvider(widget.claimId));
      }
      setState(() => _loading = false);
    } on DioException catch (error) {
      if (mounted) {
        setState(() {
          _error = _apiError(error);
          _loading = false;
        });
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  String _apiError(DioException error) {
    final response = error.response?.data;
    if (response is Map && response['detail'] is String) {
      return response['detail'] as String;
    }
    return error.message ?? 'The backend request failed.';
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final documents = ref
        .watch(claimDocumentsProvider)
        .where((item) => item.claimId == widget.claimId)
        .toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'ஆவணப் பணிப்பகுதி' : widget.title,
                subtitle: '${widget.claimId} • $ta',
                trailing: StatusPill(
                  label: widget.screenId,
                  tone: StatusPillTone.info,
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: InputDecoration(
                        labelText: ta ? 'ஆவண வகை' : 'Document category',
                      ),
                      items:
                          const [
                                'Health Insurance Policy',
                                'Claim Rejection Letter',
                                'Hospital Final Bill',
                                'Discharge Summary',
                                'Medical Report',
                                'Prescription',
                                'Diagnostic Report',
                                'Claim Submission Document',
                                'Other Supporting Evidence',
                              ]
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                      onChanged: (value) =>
                          setState(() => _category = value ?? _category),
                    ),
                    const SizedBox(height: 12),
                    if (_error != null)
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.error),
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _loading ? null : _pick,
                      icon: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file_outlined),
                      label: Text(
                        _loading
                            ? (ta ? 'தேர்ந்தெடுக்கிறது...' : 'Selecting...')
                            : (ta ? 'ஆவணத்தைப் பதிவேற்று' : 'Upload Document'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (documents.isEmpty)
                AppCard(
                  child: Text(
                    ta
                        ? 'இந்தக் கோரிக்கைக்கு ஆவணங்கள் இல்லை.'
                        : 'No documents are uploaded for this claim.',
                  ),
                )
              else
                for (final document in documents)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            color: AppColors.secondaryBlue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(document.name),
                                Text(
                                  '${document.category} • ${(document.sizeBytes / 1024).toStringAsFixed(0)} KB',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: ta ? 'நீக்கு' : 'Delete',
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: Text(
                                    ta
                                        ? 'ஆவணத்தை நீக்கவா?'
                                        : 'Delete document?',
                                  ),
                                  content: Text(document.name),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, false),
                                      child: Text(ta ? 'ரத்து செய்' : 'Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, true),
                                      child: Text(ta ? 'நீக்கு' : 'Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                try {
                                  if (!ref.read(useMockRepositoriesProvider)) {
                                    await ref
                                        .read(apiClaimRepositoryProvider)
                                        .deleteDocument(
                                          claimId: widget.claimId,
                                          documentId: document.id,
                                        );
                                  }
                                  ref
                                      .read(claimDocumentsProvider.notifier)
                                      .remove(document.id);
                                  if (!ref.read(useMockRepositoriesProvider)) {
                                    ref.invalidate(claimsListProvider);
                                    ref.invalidate(
                                      claimAnalysisProvider(widget.claimId),
                                    );
                                  }
                                  if (mounted) setState(() => _error = null);
                                } on DioException catch (error) {
                                  if (mounted) {
                                    setState(() => _error = _apiError(error));
                                  }
                                } on Exception catch (error) {
                                  if (mounted) {
                                    setState(() => _error = error.toString());
                                  }
                                }
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnalysisWorkspaceScreen extends ConsumerWidget {
  const AnalysisWorkspaceScreen({
    required this.claimId,
    required this.screenId,
    required this.title,
    super.key,
  });
  final String claimId;
  final String screenId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final analysisAsync = ref.watch(claimAnalysisProvider(claimId));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? _localizedTitle(title) : title,
                subtitle: claimId,
                trailing: StatusPill(
                  label: screenId,
                  tone: StatusPillTone.info,
                ),
              ),
              const SizedBox(height: 16),
              analysisAsync.when(
                loading: () => const AppCard(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analysis could not be loaded: $error',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.error),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            ref.invalidate(claimAnalysisProvider(claimId)),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry analysis'),
                      ),
                    ],
                  ),
                ),
                data: (analysis) => _ClaimAnalysisView(analysis: analysis),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _localizedTitle(String value) {
    if (value.contains('Rejection')) return 'நிராகரிப்பு பகுப்பாய்வு';
    if (value.contains('Financial')) return 'நிதிப் பகுப்பாய்வு';
    if (value.contains('Evidence')) return 'மருத்துவ ஆதார ஒப்பீடு';
    if (value.contains('Policy')) return 'பாலிசி பிரிவு சரிபார்ப்பு';
    if (value.contains('Conflict')) return 'பாலிசி-நிராகரிப்பு முரண்பாடு';
    if (value.contains('Findings')) return 'கண்டறிதல்கள்';
    return value;
  }
}

class ReadinessWorkspaceScreen extends ConsumerWidget {
  const ReadinessWorkspaceScreen({required this.claimId, super.key});

  final String claimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsync = ref.watch(claimAnalysisProvider(claimId));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                title: 'Preparation Readiness, Not Chance of Approval',
                subtitle: 'Calculated from this claim’s uploaded documents and extracted information.',
              ),
              const SizedBox(height: 16),
              analysisAsync.when(
                loading: () => const AppCard(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Readiness could not be loaded: $error',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.error),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            ref.invalidate(claimAnalysisProvider(claimId)),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry readiness'),
                      ),
                    ],
                  ),
                ),
                data: (analysis) => _ReadinessDetails(analysis: analysis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClaimAnalysisView extends StatelessWidget {
  const _ClaimAnalysisView({required this.analysis});

  final ClaimAnalysisRecord analysis;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          color: analysis.isDemo
              ? AppColors.warningContainer
              : AppColors.surfaceContainerLow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                analysis.isDemo
                    ? 'Demo mode — no real document analysis'
                    : 'Analysis mode: ${analysis.analysisMode}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Text(analysis.notice),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (analysis.documents.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  analysis.isDemo
                      ? 'Real extracted document text is not available in demo mode.'
                      : 'No documents have been uploaded for this claim.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (!analysis.isDemo) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () =>
                        context.go(AppRoutes.docUploadCenter(analysis.claimId)),
                    icon: const Icon(Icons.upload_file_outlined),
                    label: const Text('Upload claim documents'),
                  ),
                ],
              ],
            ),
          )
        else
          for (final document in analysis.documents) ...[
            _AnalysisDocumentCard(document: document),
            const SizedBox(height: 12),
          ],
        if (!analysis.isDemo) ...[
          const SizedBox(height: 12),
          _ReadinessDetails(analysis: analysis),
        ],
      ],
    );
  }
}

class _AnalysisDocumentCard extends StatelessWidget {
  const _AnalysisDocumentCard({required this.document});

  final AnalysisDocumentRecord document;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(document.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            '${document.documentTypeLabel} • Upload category: ${document.category}',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: document.textAvailable
                    ? 'Text extracted'
                    : document.extractionStatus,
                tone: document.textAvailable
                    ? StatusPillTone.success
                    : StatusPillTone.warning,
              ),
              if (document.classificationUncertain)
                const StatusPill(
                  label: 'Type uncertain',
                  tone: StatusPillTone.warning,
                ),
            ],
          ),
          if (document.facts.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Documented text (not independently verified)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            for (final fact in document.facts) ...[
              const SizedBox(height: 8),
              Text('${fact.field.replaceAll('_', ' ')}: ${fact.value}'),
              Text(
                '“${fact.excerpt}”',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ],
          ],
          if (document.findings.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final finding in document.findings)
              _AnalysisFinding(finding: finding),
          ],
          if (document.missingInformation.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final item in document.missingInformation)
              Text('Information unavailable: $item'),
          ],
        ],
      ),
    );
  }
}

class _AnalysisFinding extends StatelessWidget {
  const _AnalysisFinding({required this.finding});

  final AnalysisFindingRecord finding;

  @override
  Widget build(BuildContext context) {
    final isUncertain = finding.verificationStatus == 'uncertain';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isUncertain ? Icons.help_outline : Icons.fact_check_outlined,
            size: 18,
            color: isUncertain ? AppColors.warning : AppColors.secondaryBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(finding.summary),
                if (finding.excerpt != null)
                  Text(
                    'Source text: “${finding.excerpt}”',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisConflictsCard extends StatelessWidget {
  const _AnalysisConflictsCard({required this.conflicts});

  final List<AnalysisConflictRecord> conflicts;

  @override
  Widget build(BuildContext context) {
    return _AnalysisTextListCard(
      title: 'Conflicting information',
      icon: Icons.compare_arrows_outlined,
      items: [
        for (final conflict in conflicts)
          '${conflict.field.replaceAll('_', ' ')}: '
              '${conflict.values.map((item) => '${item.value} (${item.documentName})').join('; ')}'
              '${conflict.claimRecordValue == null ? '' : '; claim record: ${conflict.claimRecordValue}'}',
      ],
    );
  }
}

class _AnalysisTextListCard extends StatelessWidget {
  const _AnalysisTextListCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.warning),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $item'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReadinessDetails extends StatelessWidget {
  const _ReadinessDetails({required this.analysis});

  final ClaimAnalysisRecord analysis;

  @override
  Widget build(BuildContext context) {
    final readiness = analysis.readiness;
    if (readiness == null) {
      return AppCard(
        child: Text(
          analysis.notice,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                readiness.label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.primaryNavy),
              ),
              const SizedBox(height: 10),
              ReadinessProgressBar(
                readiness: readiness.toBreakdown(),
                showDisclaimer: true,
              ),
              const SizedBox(height: 12),
              for (final factor in readiness.factors) ...[
                Row(
                  children: [
                    Expanded(child: Text(factor.label)),
                    Text('${factor.score} / ${factor.maxScore}'),
                  ],
                ),
                Text(
                  factor.rationale,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        if (analysis.missingDocuments.isNotEmpty)
          _AnalysisTextListCard(
            title: 'Missing documents',
            icon: Icons.folder_off_outlined,
            items: analysis.missingDocuments,
          ),
        if (analysis.missingInformation.isNotEmpty)
          _AnalysisTextListCard(
            title: 'Missing information',
            icon: Icons.help_outline,
            items: analysis.missingInformation,
          ),
        if (analysis.evidenceGaps.isNotEmpty)
          _AnalysisTextListCard(
            title: 'Evidence gaps',
            icon: Icons.warning_amber_outlined,
            items: analysis.evidenceGaps,
          ),
        if (analysis.conflicts.isNotEmpty)
          _AnalysisConflictsCard(conflicts: analysis.conflicts),
        if (analysis.recommendations.isNotEmpty)
          _AnalysisTextListCard(
            title: 'Recommendations',
            icon: Icons.lightbulb_outline,
            items: analysis.recommendations,
          ),
      ],
    );
  }
}

class AppealWorkspaceScreen extends ConsumerStatefulWidget {
  const AppealWorkspaceScreen({
    required this.claimId,
    required this.screenId,
    required this.title,
    super.key,
  });
  final String claimId;
  final String screenId;
  final String title;

  @override
  ConsumerState<AppealWorkspaceScreen> createState() =>
      _AppealWorkspaceScreenState();
}

class _AppealWorkspaceScreenState extends ConsumerState<AppealWorkspaceScreen> {
  final _draftController = TextEditingController();
  bool _generating = false;
  bool _saving = false;
  String? _generationError;
  List<Map<String, dynamic>> _conflicts = const [];
  List<String> _missingInformation = const [];

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (ref.read(useMockRepositoriesProvider)) {
      setState(
        () => _generationError = 'Appeal generation requires an authenticated live claim. Demo records are synthetic.',
      );
      return;
    }
    setState(() {
      _generating = true;
      _generationError = null;
    });
    try {
      final generated = await ref
          .read(apiClaimRepositoryProvider)
          .generateAppeal(widget.claimId);
      if (!mounted) return;
      _draftController.text = generated.content;
      _conflicts = generated.conflicts;
      _missingInformation = generated.missingInformation;
      ref
          .read(appealDraftProvider.notifier)
          .setDraft(
            AppealDraftRecord(
              id: generated.id,
              claimId: widget.claimId,
              title: 'Appeal Draft',
              content: generated.content,
              updatedAt: DateTime.now(),
            ),
          );
      ref.invalidate(savedAppealDraftsProvider(widget.claimId));
    } on DioException catch (error) {
      if (mounted) setState(() => _generationError = _apiError(error));
    } on Exception {
      if (mounted) {
        setState(
          () => _generationError =
              'Unable to generate the appeal draft. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _saveDraft() async {
    final draft = ref.read(appealDraftProvider);
    if (draft == null || draft.claimId != widget.claimId) return;
    setState(() {
      _saving = true;
      _generationError = null;
    });
    final content = _draftController.text;
    try {
      if (!ref.read(useMockRepositoriesProvider)) {
        await ref
            .read(apiClaimRepositoryProvider)
            .updateAppeal(
              claimId: widget.claimId,
              appealId: draft.id,
              content: content,
            );
      }
      if (!mounted) return;
      ref
          .read(appealDraftProvider.notifier)
          .setDraft(
            AppealDraftRecord(
              id: draft.id,
              claimId: draft.claimId,
              title: draft.title,
              content: content,
              updatedAt: DateTime.now(),
            ),
          );
      ref.invalidate(savedAppealDraftsProvider(widget.claimId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(useMockRepositoriesProvider)
                ? 'Demo draft saved locally.'
                : 'Draft saved securely.',
          ),
        ),
      );
    } on DioException catch (error) {
      if (mounted) setState(() => _generationError = _apiError(error));
    } on Exception {
      if (mounted) {
        setState(
          () => _generationError = 'Unable to save the draft. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _apiError(DioException error) {
    final response = error.response?.data;
    if (response is Map && response['detail'] is String) {
      return response['detail'] as String;
    }
    return error.message ?? 'The backend request failed.';
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final draft = ref.watch(appealDraftProvider);
    ref.listen(savedAppealDraftsProvider(widget.claimId), (previous, next) {
      final savedDrafts = next.asData?.value;
      if (savedDrafts == null || savedDrafts.isEmpty) return;
      final currentDraft = ref.read(appealDraftProvider);
      if (currentDraft?.claimId == widget.claimId ||
          _draftController.text.isNotEmpty) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _draftController.text.isNotEmpty) return;
        final latest = savedDrafts.first;
        _draftController.text = latest.content;
        ref.read(appealDraftProvider.notifier).setDraft(latest);
      });
    });
    if (_draftController.text.isEmpty && draft?.claimId == widget.claimId) {
      _draftController.text = draft!.content;
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'மேல்முறையீட்டுப் பணிப்பகுதி' : widget.title,
                subtitle: widget.claimId,
                trailing: StatusPill(
                  label: widget.screenId,
                  tone: StatusPillTone.info,
                ),
              ),
              const SizedBox(height: 16),
              if (_generationError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _generationError!,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.error),
                  ),
                ),
              if (_conflicts.isNotEmpty || _missingInformation.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ta ? 'சரிபார்ப்பு தேவை' : 'Review before sending',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        for (final conflict in _conflicts)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '${conflict['field']}: claim record says '
                              '${conflict['claim_record_value'] ?? 'not recorded'}, '
                              'documents say '
                              '${(conflict['document_values'] as List<dynamic>).join(', ')}',
                            ),
                          ),
                        for (final missing in _missingInformation)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(missing),
                          ),
                      ],
                    ),
                  ),
                ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'விளக்கத்திற்கான வரைவு' : 'Evidence-based draft',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ta
                          ? 'வரைவு உண்மையான கோரிக்கை விவரங்களையும் பதிவேற்றப்பட்ட ஆதாரங்களையும் மட்டுமே பயன்படுத்தும்.'
                          : 'The draft uses actual claim details and available evidence only. It does not assert approval probability or insurer liability.',
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _generating ? null : _generate,
                      icon: _generating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.edit_document),
                      label: Text(
                        _generating
                            ? (ta
                                  ? 'வரைவு உருவாகிறது...'
                                  : 'Generating draft...')
                            : (ta ? 'வரைவை உருவாக்கு' : 'Generate Draft'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: TextField(
                  controller: _draftController,
                  minLines: 12,
                  maxLines: 24,
                  decoration: InputDecoration(
                    labelText: ta ? 'மேல்முறையீட்டு வரைவு' : 'Appeal draft',
                    alignLabelWithHint: true,
                  ),
                  onChanged: (value) {
                    final current = ref.read(appealDraftProvider);
                    if (current != null && current.claimId == widget.claimId) {
                      ref
                          .read(appealDraftProvider.notifier)
                          .setDraft(
                            AppealDraftRecord(
                              id: current.id,
                              claimId: current.claimId,
                              title: current.title,
                              content: value,
                              updatedAt: DateTime.now(),
                            ),
                          );
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: _draftController.text.trim().isEmpty
                        ? null
                        : () => context.go(
                            '/appeals/${draft?.id ?? 'new'}/preview',
                          ),
                    icon: const Icon(Icons.visibility_outlined),
                    label: Text(ta ? 'முன்னோட்டம்' : 'Preview Draft'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: _draftController.text),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ta ? 'வரைவு நகலெடுக்கப்பட்டது' : 'Draft copied',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_outlined),
                    label: Text(ta ? 'நகலெடு' : 'Copy'),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        _saving ||
                            draft?.claimId != widget.claimId ||
                            _draftController.text.trim().isEmpty
                        ? null
                        : _saveDraft,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _saving
                          ? (ta ? 'சேமிக்கிறது...' : 'Saving...')
                          : (ta ? 'வரைவைச் சேமி' : 'Save Draft'),
                    ),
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

class TrackingWorkspaceScreen extends ConsumerStatefulWidget {
  const TrackingWorkspaceScreen({
    required this.claimId,
    required this.screenId,
    required this.title,
    super.key,
  });
  final String claimId;
  final String screenId;
  final String title;

  @override
  ConsumerState<TrackingWorkspaceScreen> createState() =>
      _TrackingWorkspaceScreenState();
}

class _TrackingWorkspaceScreenState
    extends ConsumerState<TrackingWorkspaceScreen> {
  final _channel = TextEditingController(text: 'Insurer portal');
  final _insurer = TextEditingController();
  final _reference = TextEditingController();
  final _statusDescription = TextEditingController();
  DateTime _submittedAt = DateTime.now();
  DateTime _statusOccurredAt = DateTime.now();
  ClaimStatus _selectedStatus = ClaimStatus.documentsPending;
  bool _actuallySubmitted = false;
  bool _recording = false;
  bool _updatingStatus = false;

  @override
  void dispose() {
    _channel.dispose();
    _insurer.dispose();
    _reference.dispose();
    _statusDescription.dispose();
    super.dispose();
  }

  Future<void> _recordSubmission() async {
    if (!_actuallySubmitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Confirm that you actually submitted this appeal.'),
        ),
      );
      return;
    }
    if (_channel.text.trim().isEmpty || _insurer.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter the submission method and insurer/TPA name.'),
        ),
      );
      return;
    }
    setState(() => _recording = true);
    try {
      final method = _channel.text.trim();
      final insurer = _insurer.text.trim();
      final reference = _reference.text.trim();
      if (ref.read(useMockRepositoriesProvider)) {
        ref
            .read(submissionsProvider.notifier)
            .add(
              SubmissionRecord(
                id: 'DEMO-SUB-${DateTime.now().millisecondsSinceEpoch}',
                claimId: widget.claimId,
                channel: method,
                insurerName: insurer,
                reference: reference.isEmpty ? null : reference,
                submittedAt: _submittedAt,
              ),
            );
        ref
            .read(claimEventsProvider.notifier)
            .add(
              ClaimEventRecord(
                id: 'DEMO-EVT-${DateTime.now().millisecondsSinceEpoch}',
                claimId: widget.claimId,
                title: 'Appeal submitted',
                detail: 'Demo record entered by the user.',
                timestamp: _submittedAt,
                eventType: 'submission',
                status: ClaimStatus.submitted,
              ),
            );
      } else {
        await ref
            .read(apiClaimRepositoryProvider)
            .recordSubmission(
              claimId: widget.claimId,
              submittedAt: _submittedAt,
              submissionMethod: method,
              insurerName: insurer,
              referenceNumber: reference.isEmpty ? null : reference,
            );
      }
      _refreshTracking();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User-recorded submission saved.')),
        );
      }
    } on DioException catch (error) {
      _showApiError(error);
    } finally {
      if (mounted) setState(() => _recording = false);
    }
  }

  Future<void> _updateStatus() async {
    if (_statusDescription.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Describe the actual communication or status change.'),
        ),
      );
      return;
    }
    setState(() => _updatingStatus = true);
    try {
      final description = _statusDescription.text.trim();
      if (ref.read(useMockRepositoriesProvider)) {
        ref
            .read(claimEventsProvider.notifier)
            .add(
              ClaimEventRecord(
                id: 'DEMO-EVT-${DateTime.now().millisecondsSinceEpoch}',
                claimId: widget.claimId,
                title: 'Claim status updated: ${_selectedStatus.displayLabel}',
                detail: 'Demo user-recorded update: $description',
                timestamp: _statusOccurredAt,
                eventType: 'status_update',
                status: _selectedStatus,
              ),
            );
      } else {
        await ref
            .read(apiClaimRepositoryProvider)
            .updateClaimStatus(
              claimId: widget.claimId,
              status: _selectedStatus,
              description: description,
              occurredAt: _statusOccurredAt,
            );
      }
      _refreshTracking();
      _statusDescription.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Claim status update saved.')),
        );
      }
    } on DioException catch (error) {
      _showApiError(error);
    } finally {
      if (mounted) setState(() => _updatingStatus = false);
    }
  }

  void _refreshTracking() {
    ref.invalidate(claimsListProvider);
    ref.invalidate(claimEventsForClaimProvider(widget.claimId));
    ref.invalidate(claimSubmissionsProvider(widget.claimId));
    ref.invalidate(notificationsProvider);
  }

  void _showApiError(DioException error) {
    final responseData = error.response?.data;
    final detail = responseData is Map<String, dynamic>
        ? responseData['detail']?.toString()
        : null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          detail ?? error.message ?? 'The tracking update could not be saved.',
        ),
      ),
    );
  }

  Future<DateTime?> _pickDate(DateTime initialDate) => showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(2000),
    lastDate: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final claimAsync = ref.watch(claimsListProvider);
    final eventsAsync = ref.watch(claimEventsForClaimProvider(widget.claimId));
    final submissionsAsync = ref.watch(
      claimSubmissionsProvider(widget.claimId),
    );
    final events = eventsAsync.asData?.value ?? const <ClaimEventRecord>[];
    var statusFromTimeline = ClaimStatus.unknown;
    for (final event in events) {
      if (event.status != null) statusFromTimeline = event.status!;
    }
    final claim = claimAsync.asData?.value
        .where((item) => item.id == widget.claimId)
        .firstOrNull;
    final currentStatus = statusFromTimeline != ClaimStatus.unknown
        ? statusFromTimeline
        : claim?.status ?? ClaimStatus.unknown;
    final reminders = ref.watch(remindersProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'மேல்முறையீட்டுக் கண்காணிப்பு' : widget.title,
                subtitle: widget.claimId,
                trailing: StatusPill(
                  label: widget.screenId,
                  tone: StatusPillTone.info,
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'தற்போதைய நிலை' : 'Current Claim Status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (claimAsync.isLoading && claim == null)
                      const LinearProgressIndicator()
                    else if (claimAsync.hasError && claim == null)
                      Text(
                        ta
                            ? 'கோரிக்கை நிலையை ஏற்ற முடியவில்லை: ${claimAsync.error}'
                            : 'Could not load claim status: ${claimAsync.error}',
                      )
                    else
                      StatusPill(
                        label: currentStatus.displayLabel,
                        tone: currentStatus == ClaimStatus.rejected
                            ? StatusPillTone.error
                            : StatusPillTone.info,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'நிலை புதுப்பிப்பு' : 'Record Status Update',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Record only an actual insurer communication or a preparation change.',
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ClaimStatus>(
                      initialValue: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: ta ? 'புதிய நிலை' : 'New status',
                      ),
                      items: [
                        for (final status in ClaimStatus.values)
                          if (status != ClaimStatus.submitted &&
                              status != ClaimStatus.inReview &&
                              status != ClaimStatus.closed &&
                              status != ClaimStatus.unknown)
                            DropdownMenuItem(
                              value: status,
                              child: Text(status.displayLabel),
                            ),
                      ],
                      onChanged: _updatingStatus
                          ? null
                          : (status) {
                              if (status != null) {
                                setState(() => _selectedStatus = status);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _statusDescription,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: ta
                            ? 'தொடர்பு விவரம்'
                            : 'Communication or update description',
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _updatingStatus
                          ? null
                          : () async {
                              final date = await _pickDate(_statusOccurredAt);
                              if (date != null) {
                                setState(() => _statusOccurredAt = date);
                              }
                            },
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        '${ta ? 'தேதி' : 'Date'}: ${AppFormatters.date(_statusOccurredAt)}',
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _updatingStatus ? null : _updateStatus,
                      child: Text(
                        _updatingStatus
                            ? (ta ? 'பதிவிடுகிறது...' : 'Saving...')
                            : (ta ? 'நிலையைப் புதுப்பி' : 'Update Status'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'சமர்ப்பிப்பு பதிவு' : 'Record Submission',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _channel,
                      decoration: InputDecoration(
                        labelText: ta
                            ? 'சமர்ப்பிப்பு வழி'
                            : 'Submission channel',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _insurer,
                      decoration: InputDecoration(
                        labelText: ta
                            ? 'காப்பீட்டாளர்/TPA'
                            : 'Insurer/TPA name',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _recording
                          ? null
                          : () async {
                              final date = await _pickDate(_submittedAt);
                              if (date != null) {
                                setState(() => _submittedAt = date);
                              }
                            },
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        '${ta ? 'சமர்ப்பித்த தேதி' : 'Submission date'}: ${AppFormatters.date(_submittedAt)}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _reference,
                      decoration: InputDecoration(
                        labelText: ta
                            ? 'குறிப்பு எண் (விருப்பமானது)'
                            : 'Reference number (optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _actuallySubmitted,
                      onChanged: _recording
                          ? null
                          : (confirmed) => setState(
                              () => _actuallySubmitted = confirmed ?? false,
                            ),
                      title: Text(
                        ta
                            ? 'இந்த மேல்முறையீட்டை உண்மையில் சமர்ப்பித்தேன்'
                            : 'I confirm I actually submitted this appeal',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _recording ? null : _recordSubmission,
                      child: Text(
                        _recording
                            ? (ta ? 'பதிவிடுகிறது...' : 'Recording...')
                            : (ta
                                  ? 'சமர்ப்பிப்பைப் பதிவு செய்'
                                  : 'Record Submission'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'நினைவூட்டல்கள்' : 'Follow-up Reminders',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final reminder in reminders)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.notifications_outlined),
                        title: Text(AppFormatters.date(reminder)),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => ref
                              .read(remindersProvider.notifier)
                              .remove(reminder),
                        ),
                      ),
                    if (reminders.isEmpty)
                      Text(
                        ta
                            ? 'நினைவூட்டல்கள் இல்லை.'
                            : 'No reminders have been set.',
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(
                            const Duration(days: 7),
                          ),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (date != null) {
                          ref.read(remindersProvider.notifier).add(date);
                        }
                      },
                      icon: const Icon(Icons.add_alarm_outlined),
                      label: Text(ta ? 'நினைவூட்டல் சேர்' : 'Add Reminder'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ta ? 'சமர்ப்பிப்பு வரலாறு' : 'Submission History',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (submissionsAsync.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (submissionsAsync.hasError)
                AppCard(
                  child: Text(
                    ta
                        ? 'சமர்ப்பிப்பு வரலாற்றை ஏற்ற முடியவில்லை: ${submissionsAsync.error}'
                        : 'Could not load submission history: ${submissionsAsync.error}',
                  ),
                )
              else if (submissionsAsync.asData!.value.isEmpty)
                AppCard(
                  child: Text(
                    ta
                        ? 'பயனர் பதிவு செய்த சமர்ப்பிப்பு இல்லை.'
                        : 'No user-recorded submission is available.',
                  ),
                )
              else
                for (final submission in submissionsAsync.asData!.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            submission.channel,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(submission.insurerName),
                          if (submission.reference?.isNotEmpty == true)
                            Text('Reference: ${submission.reference}'),
                          Text(AppFormatters.date(submission.submittedAt)),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 16),
              Text(
                ta ? 'கோரிக்கை காலவரிசை' : 'Claim Timeline',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (eventsAsync.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (eventsAsync.hasError)
                AppCard(
                  child: Text(
                    ta
                        ? 'காலவரிசையை ஏற்ற முடியவில்லை: ${eventsAsync.error}'
                        : 'Could not load claim timeline: ${eventsAsync.error}',
                  ),
                )
              else if (events.isEmpty)
                AppCard(
                  child: Text(
                    ta
                        ? 'காலவரிசை நிகழ்வுகள் இல்லை.'
                        : 'No timeline events yet.',
                  ),
                )
              else
                for (final event in events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.timeline_outlined),
                        title: Text(event.title),
                        subtitle: Text(
                          '${event.detail}\n${AppFormatters.date(event.timestamp)}',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountFeatureScreen extends ConsumerStatefulWidget {
  const AccountFeatureScreen({
    required this.screenId,
    required this.title,
    super.key,
  });
  final String screenId;
  final String title;

  @override
  ConsumerState<AccountFeatureScreen> createState() =>
      _AccountFeatureScreenState();
}

class _AccountFeatureScreenState extends ConsumerState<AccountFeatureScreen> {
  bool _highContrast = false;
  bool _deleteConfirmed = false;

  Future<void> _savePreferences({
    bool? emailNotifications,
    bool? appNotifications,
    String? language,
  }) async {
    try {
      await ref.read(accountPreferencesProvider.future);
      await ref
          .read(accountPreferencesProvider.notifier)
          .savePreferences(
            emailNotifications: emailNotifications,
            appNotifications: appNotifications,
            language: language,
          );
    } on DioException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save account preferences.')),
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save preferences: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final preferences = ref.watch(accountPreferencesProvider);
    final showNotificationPreferences =
        widget.screenId == 'S59' || widget.screenId == 'S62';
    final showLanguagePreference = widget.screenId == 'S60';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'கணக்கு அமைப்புகள்' : widget.title,
                subtitle: ta
                    ? 'தனியுரிமை மற்றும் அணுகல்'
                    : 'Privacy and preferences',
                trailing: StatusPill(
                  label: widget.screenId,
                  tone: StatusPillTone.info,
                ),
              ),
              const SizedBox(height: 16),
              if (showNotificationPreferences)
                preferences.when(
                  loading: () => const AppCard(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stackTrace) => AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ta
                              ? 'அறிவிப்பு விருப்பங்களை ஏற்ற முடியவில்லை: $error'
                              : 'Could not load notification preferences: $error',
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(accountPreferencesProvider),
                          child: Text(ta ? 'மீண்டும் முயற்சி' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                  data: (value) => AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ta ? 'அறிவிப்பு அமைப்புகள்' : 'Notification Settings',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: value.emailNotifications,
                          onChanged: (enabled) =>
                              _savePreferences(emailNotifications: enabled),
                          title: Text(
                            ta
                                ? 'மின்னஞ்சல் அறிவிப்புகள்'
                                : 'Email notifications',
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: value.appNotifications,
                          onChanged: (enabled) =>
                              _savePreferences(appNotifications: enabled),
                          title: Text(
                            ta
                                ? 'பயன்பாட்டு அறிவிப்புகள்'
                                : 'App notifications',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (showLanguagePreference)
                preferences.when(
                  loading: () => const AppCard(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stackTrace) => AppCard(
                    child: Text(
                      ta
                          ? 'மொழி விருப்பத்தை ஏற்ற முடியவில்லை: $error'
                          : 'Could not load language preference: $error',
                    ),
                  ),
                  data: (value) => AppCard(
                    child: DropdownButtonFormField<String>(
                      initialValue: value.language,
                      decoration: InputDecoration(
                        labelText: ta ? 'மொழி' : 'Language',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'ta', child: Text('தமிழ்')),
                      ],
                      onChanged: (language) {
                        if (language != null) {
                          _savePreferences(language: language);
                        }
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'அணுகல் அமைப்புகள்' : 'Accessibility',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _highContrast,
                      onChanged: (value) =>
                          setState(() => _highContrast = value),
                      title: Text(ta ? 'அதிக மாறுபாடு' : 'High contrast'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => context.go(AppRoutes.accountLanguage),
                      child: Text(ta ? 'மொழியை மாற்று' : 'Change Language'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ta ? 'தரவுகளை நீக்குதல்' : 'Delete account data',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _deleteConfirmed,
                      onChanged: (value) =>
                          setState(() => _deleteConfirmed = value ?? false),
                      title: Text(
                        ta
                            ? 'எனது உள்ளூர் மாதிரி கோரிக்கைகள் மற்றும் ஆவணங்களை நீக்க சம்மதிக்கிறேன்'
                            : 'I confirm deletion of my local demo claims and documents',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _deleteConfirmed
                          ? () {
                              ref
                                  .read(createdClaimsProvider.notifier)
                                  .clearCreated();
                              ref
                                  .read(claimDocumentsProvider.notifier)
                                  .removeCreated();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ta
                                        ? 'நீக்குதல் கோரிக்கை பதிவு செய்யப்பட்டது'
                                        : 'Deletion request recorded',
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: AppColors.onError,
                      ),
                      child: Text(
                        ta ? 'தரவுகளை நீக்க கேள்' : 'Request Data Deletion',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
