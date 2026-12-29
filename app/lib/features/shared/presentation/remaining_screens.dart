import 'package:file_picker/file_picker.dart';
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
import '../../../core/widgets/provenance_badge.dart';
import '../../../core/widgets/status_pill.dart';
import '../../shared/data/mock_repository.dart';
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
                subtitle: '$module • ${ta ? 'உயர்த்திய பணிப்பகுதி' : 'Connected claim workflow'}',
                trailing: StatusPill(label: screenId, tone: StatusPillTone.info),
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FeatureRow(
                      icon: Icons.verified_outlined,
                      title: ta ? 'சரிபார்க்கப்பட்ட தகவல்' : 'Verified information',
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
                  child: Text(ta ? 'இன்னும் நடவடிக்கைகள் இல்லை.' : 'No case history yet.'),
                )
              else
                for (final event in events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.history, color: AppColors.secondaryBlue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: Theme.of(context).textTheme.titleMedium,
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

  Future<void> _pick() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (file == null) {
        setState(() => _loading = false);
        return;
      }
      final size = await file.length();
      if (size == null || size > 15 * 1024 * 1024) {
        setState(() {
          _error = size == null
              ? 'The file size could not be verified.'
              : 'File exceeds the 15 MB limit.';
          _loading = false;
        });
        return;
      }
      ref.read(claimDocumentsProvider.notifier).add(
            ClaimDocumentRecord(
              id: 'DOC-${DateTime.now().millisecondsSinceEpoch}',
              claimId: widget.claimId,
              name: file.name,
              category: _category,
              sizeBytes: size,
              status: UploadedDocumentStatus.uploaded,
              uploadedAt: DateTime.now(),
            ),
          );
      setState(() => _loading = false);
    } catch (_) {
      setState(() {
        _error = 'The document could not be selected.';
        _loading = false;
      });
    }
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
                      items: const [
                        'Health Insurance Policy',
                        'Claim Rejection Letter',
                        'Hospital Final Bill',
                        'Discharge Summary',
                        'Medical Report',
                        'Prescription',
                        'Diagnostic Report',
                        'Claim Submission Document',
                        'Other Supporting Evidence',
                      ].map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _category = value ?? _category),
                    ),
                    const SizedBox(height: 12),
                    if (_error != null)
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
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
                                  title: Text(ta ? 'ஆவணத்தை நீக்கவா?' : 'Delete document?'),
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
                                ref
                                    .read(claimDocumentsProvider.notifier)
                                    .remove(document.id);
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
    final claim = ref
        .watch(claimsListProvider)
        .where((item) => item.id == claimId)
        .firstOrNull;
    final baseDocuments = ref
        .watch(claimDocumentsProvider)
        .where((item) => item.claimId == claimId)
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
                title: ta ? _localizedTitle(title) : title,
                subtitle: claimId,
                trailing: StatusPill(label: screenId, tone: StatusPillTone.info),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: claim == null
                    ? Text(ta ? 'கோரிக்கை கிடைக்கவில்லை.' : 'Claim not found.')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ta ? 'நிராகரிப்பு காரணம்' : 'Rejection reason',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(claim.rejectionReasonSummary),
                          const SizedBox(height: 12),
                          ProvenanceBadge(provenance: claim.provenance),
                          const SizedBox(height: 16),
                          Text(
                            ta ? 'ஆவண நிலை' : 'Document status',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          if (baseDocuments.isEmpty)
                            Text(
                              ta
                                  ? 'பகுப்பாய்விற்கு ஆவணங்கள் இல்லை.'
                                  : 'No documents are available for analysis.',
                            )
                          else
                            for (final document in baseDocuments)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.description_outlined,
                                      size: 18,
                                      color: AppColors.secondaryBlue,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(document.name)),
                                    StatusPill(
                                      label: document.status.name,
                                      tone: document.status ==
                                              UploadedDocumentStatus.validated
                                          ? StatusPillTone.success
                                          : StatusPillTone.warning,
                                    ),
                                  ],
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
                      ta ? 'விளக்கம்' : 'Interpretation',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ta
                          ? 'இது உறுதிசெய்யப்பட்ட தகவல்களுடன் மட்டுமே இருக்கும்; கற்பனை பாலிசி விதிகள் அல்லது மருத்துவ முடிவுகள் உருவாக்கப்படாது.'
                          : 'This module distinguishes confirmed facts, extracted text and missing information. It does not invent policy clauses or medical conclusions.',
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

class _AppealWorkspaceScreenState
    extends ConsumerState<AppealWorkspaceScreen> {
  final _draftController = TextEditingController();
  bool _generating = false;

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() => _generating = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final claim = ref
        .watch(claimsListProvider)
        .where((item) => item.id == widget.claimId)
        .firstOrNull;
    final draft = '''
Dear Appeals Review Team,

I am requesting review of claim ${widget.claimId}.
${claim == null ? '' : 'Hospital: ${claim.hospitalName}\nClaimed amount: ${AppFormatters.currency(claim.claimedAmount)}'}

The rejection should be re-evaluated only after all supporting documents have been reviewed. Any references below must be verified against the uploaded documents.

I have attached evidence available in the claim workspace. No policy clause, medical conclusion or approval decision is asserted unless it is supported by a source document.

Sincerely,
''';
    _draftController.text = draft;
    ref.read(appealDraftProvider.notifier).setDraft(
          AppealDraftRecord(
            id: 'APPEAL-${DateTime.now().millisecondsSinceEpoch}',
            claimId: widget.claimId,
            title: 'Appeal Draft',
            content: draft,
            updatedAt: DateTime.now(),
          ),
        );
    if (mounted) setState(() => _generating = false);
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final draft = ref.watch(appealDraftProvider);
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
                            ? (ta ? 'வரைவு உருவாகிறது...' : 'Generating draft...')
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
                    if (current != null) {
                      ref.read(appealDraftProvider.notifier).setDraft(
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
  final _reference = TextEditingController();
  bool _recording = false;

  @override
  void dispose() {
    _channel.dispose();
    _reference.dispose();
    super.dispose();
  }

  Future<void> _recordSubmission() async {
    if (_reference.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a submission reference')),
      );
      return;
    }
    setState(() => _recording = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    ref.read(submissionsProvider.notifier).add(
          SubmissionRecord(
            id: 'SUB-${DateTime.now().millisecondsSinceEpoch}',
            claimId: widget.claimId,
            channel: _channel.text.trim(),
            reference: _reference.text.trim(),
            submittedAt: DateTime.now(),
          ),
        );
    ref.read(claimEventsProvider.notifier).add(
          ClaimEventRecord(
            id: 'EVT-${DateTime.now().millisecondsSinceEpoch}',
            claimId: widget.claimId,
            title: 'User-recorded appeal submission',
            detail: 'Submission reference: ${_reference.text.trim()}',
            timestamp: DateTime.now(),
          ),
        );
    if (mounted) setState(() => _recording = false);
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final submissions = ref
        .watch(submissionsProvider)
        .where((item) => item.claimId == widget.claimId)
        .toList();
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
                      ta ? 'சமர்ப்பிப்பு பதிவு' : 'Record Submission',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _channel,
                      decoration: InputDecoration(
                        labelText: ta ? 'சமர்ப்பிப்பு வழி' : 'Submission channel',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _reference,
                      decoration: InputDecoration(
                        labelText: ta
                            ? 'பயனர் குறிப்பு/அடையாளம்'
                            : 'Submission reference',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _recording ? null : _recordSubmission,
                      child: Text(
                        _recording
                            ? (ta ? 'பதிவிடுகிறது...' : 'Recording...')
                            : (ta ? 'சமர்ப்பிப்பைப் பதிவு செய்' : 'Record Submission'),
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
                        ta ? 'நினைவூட்டல்கள் இல்லை.' : 'No reminders have been set.',
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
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
              if (submissions.isEmpty)
                AppCard(
                  child: Text(
                    ta
                        ? 'சமர்ப்பிப்பு இன்னும் உறுதி செய்யப்படவில்லை.'
                        : 'No user-recorded submission is available.',
                  ),
                )
              else
                for (final submission in submissions)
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
                          Text('Reference: ${submission.reference}'),
                          Text(AppFormatters.date(submission.submittedAt)),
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

class _AccountFeatureScreenState
    extends ConsumerState<AccountFeatureScreen> {
  bool _emailNotifications = true;
  bool _appNotifications = true;
  bool _highContrast = false;
  bool _deleteConfirmed = false;

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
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
                subtitle: ta ? 'தனியுரிமை மற்றும் அணுகல்' : 'Privacy and preferences',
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
                      ta ? 'அறிவிப்பு அமைப்புகள்' : 'Notification Settings',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _emailNotifications,
                      onChanged: (value) =>
                          setState(() => _emailNotifications = value),
                      title: Text(ta ? 'மின்னஞ்சல் அறிவிப்புகள்' : 'Email notifications'),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _appNotifications,
                      onChanged: (value) =>
                          setState(() => _appNotifications = value),
                      title: Text(ta ? 'பயன்பாட்டு அறிவிப்புகள்' : 'App notifications'),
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
                      child: Text(ta ? 'தரவுகளை நீக்க கேள்' : 'Request Data Deletion'),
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
