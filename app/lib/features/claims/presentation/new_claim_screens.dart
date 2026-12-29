import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../core/widgets/status_pill.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/domain/models.dart';

class NewClaimIntroScreen extends ConsumerWidget {
  const NewClaimIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: ta ? 'கோரிக்கைகளுக்குத் திரும்பு' : 'Back to My Claims',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.claims),
        ),
        title: const Text('S14'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: AppCard(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusPill(
                    label: ta ? 'புதிய கோரிக்கை அமைப்பு' : 'New Claim Setup',
                    tone: StatusPillTone.info,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    ta
                        ? 'புதிய மேல்முறையீட்டுப் பணியகத்தைத் தயாரிக்கவும்'
                        : 'Prepare a new claim appeal workspace',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.primaryNavy,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ta
                        ? 'மருத்துவமனை, பாலிசி மற்றும் நிராகரிப்பு விவரங்களை 3 படிகளில் சேகரிப்போம். தெரியாத தகவலை காலியாக விடுங்கள்; யூகிக்க வேண்டாம்.'
                        : 'We will collect hospitalisation, policy, and rejection details in 3 short steps. Leave unknown details blank—never guess.',
                  ),
                  const SizedBox(height: 20),
                  _IntroItem(
                    icon: Icons.policy_outlined,
                    title: ta ? '1. மருத்துவக் காப்பீட்டு பாலிசி' : '1. Health Insurance Policy Schedule',
                    subtitle: ta
                        ? 'பாலிசி எண், காப்பீட்டாளர் பெயர் மற்றும் பாலிசி வைத்திருப்பவர்.'
                        : 'Policy number, insurer name, and policyholder name.',
                  ),
                  _IntroItem(
                    icon: Icons.mail_outline,
                    title: ta
                        ? '2. நிராகரிப்பு அல்லது பகுதி தீர்வு கடிதம்'
                        : '2. Claim Rejection or Partial Settlement Letter',
                    subtitle: ta
                        ? 'நிராகரிப்பு தேதி, நிராகரித்த தொகை மற்றும் கூறப்பட்ட காரணம்.'
                        : 'Rejection date, rejected amount, and stated reason.',
                  ),
                  _IntroItem(
                    icon: Icons.local_hospital_outlined,
                    title: ta
                        ? '3. மருத்துவமனை பில் மற்றும் சிகிச்சை தேதிகள்'
                        : '3. Hospital Bill & Treatment Dates',
                    subtitle: ta
                        ? 'மருத்துவமனை பெயர், சேர்க்கை/வெளியேற்ற தேதிகள் மற்றும் கோரிய தொகை.'
                        : 'Hospital name, admission/discharge dates, and total claimed amount.',
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: () => context.go(AppRoutes.claims),
                        child: Text(ta ? 'ரத்து செய்' : 'Cancel'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => context.go(AppRoutes.newClaimInfo),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        iconAlignment: IconAlignment.end,
                        label: Text(ta ? 'கோரிக்கை படிவத்தைத் தொடங்கு' : 'Start Claim Form'),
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

class PolicyInformationScreen extends ConsumerStatefulWidget {
  const PolicyInformationScreen({super.key});

  @override
  ConsumerState<PolicyInformationScreen> createState() =>
      _PolicyInformationScreenState();
}

class _PolicyInformationScreenState
    extends ConsumerState<PolicyInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _insurer;
  late final TextEditingController _policyNumber;
  late final TextEditingController _holder;
  late final TextEditingController _policyName;
  late final TextEditingController _sumInsured;
  String _policyType = 'Individual';

  @override
  void initState() {
    super.initState();
    final draft = ref.read(newClaimDraftProvider);
    _insurer = TextEditingController(text: draft.insurerName);
    _policyNumber = TextEditingController(text: draft.policyNumber);
    _holder = TextEditingController(text: draft.policyHolderName);
    _policyName = TextEditingController(text: draft.policyName);
    _sumInsured = TextEditingController(
      text: draft.sumInsured == 0 ? '' : '${draft.sumInsured}',
    );
    if (draft.policyType.isNotEmpty) _policyType = draft.policyType;
  }

  @override
  void dispose() {
    _insurer.dispose();
    _policyNumber.dispose();
    _holder.dispose();
    _policyName.dispose();
    _sumInsured.dispose();
    super.dispose();
  }

  int _parseAmount(String value) =>
      int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final draft = ref.read(newClaimDraftProvider);
    draft.insurerName = _insurer.text.trim();
    draft.policyNumber = _policyNumber.text.trim();
    draft.policyHolderName = _holder.text.trim();
    draft.policyName = _policyName.text.trim();
    draft.policyType = _policyType;
    draft.sumInsured = _parseAmount(_sumInsured.text);
    ref.read(newClaimDraftProvider.notifier).update(draft);
    context.go(AppRoutes.newClaimRejection);
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.newClaimInfo),
        ),
        title: Text(ta ? 'படி 2 / 3' : 'Step 2 of 3'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: AppCard(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ta ? 'காப்பீட்டுப் பாலிசி தகவல்' : 'Insurance Policy Information',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.primaryNavy,
                          ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _insurer,
                      decoration: InputDecoration(
                        labelText: ta ? 'காப்பீட்டாளர் பெயர்' : 'Insurer name',
                      ),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? (ta ? 'தேவையான தகவல்' : 'This field is required')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final number = TextFormField(
                          controller: _policyNumber,
                          decoration: InputDecoration(
                            labelText: ta ? 'பாலிசி எண்' : 'Policy number',
                          ),
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? (ta ? 'தேவையான தகவல்' : 'This field is required')
                              : null,
                        );
                        final holder = TextFormField(
                          controller: _holder,
                          decoration: InputDecoration(
                            labelText: ta ? 'பாலிசி வைத்திருப்பவர்' : 'Policyholder name',
                          ),
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? (ta ? 'தேவையான தகவல்' : 'This field is required')
                              : null,
                        );
                        return constraints.maxWidth >= 600
                            ? Row(
                                children: [
                                  Expanded(child: number),
                                  const SizedBox(width: 16),
                                  Expanded(child: holder),
                                ],
                              )
                            : Column(
                                children: [
                                  number,
                                  const SizedBox(height: 16),
                                  holder,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final name = TextFormField(
                          controller: _policyName,
                          decoration: InputDecoration(
                            labelText: ta ? 'பாலிசி பெயர்' : 'Policy name',
                          ),
                        );
                        final sum = TextFormField(
                          controller: _sumInsured,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: ta ? 'காப்பீட்டு தொகை (₹)' : 'Sum insured (₹)',
                          ),
                          validator: (value) => _parseAmount(value ?? '') <= 0
                              ? (ta ? 'காப்பீட்டு தொகையை உள்ளிடவும்' : 'Enter sum insured')
                              : null,
                        );
                        final type = DropdownButtonFormField<String>(
                          initialValue: _policyType,
                          decoration: InputDecoration(
                            labelText: ta ? 'பாலிசி வகை' : 'Policy type',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Individual', child: Text('Individual')),
                            DropdownMenuItem(value: 'Family Floater', child: Text('Family Floater')),
                          ],
                          onChanged: (value) =>
                              setState(() => _policyType = value ?? 'Individual'),
                        );
                        return constraints.maxWidth >= 600
                            ? Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: name),
                                      const SizedBox(width: 16),
                                      Expanded(child: type),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  sum,
                                ],
                              )
                            : Column(
                                children: [
                                  name,
                                  const SizedBox(height: 16),
                                  type,
                                  const SizedBox(height: 16),
                                  sum,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () => context.go(AppRoutes.newClaimInfo),
                          child: Text(ta ? 'பின்செல்' : 'Back'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _save,
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          iconAlignment: IconAlignment.end,
                          label: Text(ta
                              ? 'நிராகரிப்பு தகவலுக்குத் தொடர்க'
                              : 'Continue to Rejection Info'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IntroItem extends StatelessWidget {
  const _IntroItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        color: AppColors.surfaceContainerLow,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primaryNavy),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClaimInformationScreen extends ConsumerStatefulWidget {
  const ClaimInformationScreen({super.key});

  @override
  ConsumerState<ClaimInformationScreen> createState() =>
      _ClaimInformationScreenState();
}

class _ClaimInformationScreenState
    extends ConsumerState<ClaimInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hospital = TextEditingController();
  final _claimed = TextEditingController();
  final _approved = TextEditingController();
  DateTime? _admission;
  DateTime? _discharge;
  String _relationship = 'Self';

  @override
  void initState() {
    super.initState();
    final draft = ref.read(newClaimDraftProvider);
    _hospital.text = draft.hospitalName;
    _claimed.text = draft.claimedAmount == 0
        ? ''
        : AppFormatters.currency(draft.claimedAmount);
    _approved.text =
        draft.approvedAmount == 0 ? '' : '${draft.approvedAmount}';
    _admission = draft.admissionDate;
    _discharge = draft.dischargeDate;
    _relationship = draft.patientRelationship;
  }

  @override
  void dispose() {
    _hospital.dispose();
    _claimed.dispose();
    _approved.dispose();
    super.dispose();
  }

  int _parseAmount(String value) =>
      int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _pickDate(bool admission) async {
    final initial = admission
        ? (_admission ?? DateTime.now())
        : (_discharge ?? _admission ?? DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) {
      setState(() => admission ? _admission = selected : _discharge = selected);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_admission == null || _discharge == null) return;
    if (_discharge!.isBefore(_admission!)) return;
    final draft = ref.read(newClaimDraftProvider);
    draft.patientRelationship = _relationship;
    draft.hospitalName = _hospital.text.trim();
    draft.admissionDate = _admission;
    draft.dischargeDate = _discharge;
    draft.claimedAmount = _parseAmount(_claimed.text);
    draft.approvedAmount = _parseAmount(_approved.text);
    ref.read(newClaimDraftProvider.notifier).update(draft);
    context.go(AppRoutes.newClaimPolicy);
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.newClaimIntro),
        ),
        title: Text(ta ? 'படி 1 / 3' : 'Step 1 of 3'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: AppCard(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ta
                                ? 'மருத்துவமனை மற்றும் கோரிக்கை விவரங்கள்'
                                : 'Hospital & Claim Information',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                        const ProvenanceBadge(
                          provenance: DataProvenance.syntheticDemo,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final pair = constraints.maxWidth >= 600;
                        final relationship = DropdownButtonFormField<String>(
                          initialValue: _relationship,
                          decoration: InputDecoration(
                            labelText: ta ? 'நோயாளி உறவு' : 'Patient relationship',
                          ),
                          items: [
                            for (final value in const [
                              'Self',
                              'Spouse',
                              'Parent',
                              'Child',
                            ])
                              DropdownMenuItem(value: value, child: Text(value)),
                          ],
                          onChanged: (value) =>
                              setState(() => _relationship = value ?? 'Self'),
                        );
                        final hospital = TextFormField(
                          controller: _hospital,
                          decoration: InputDecoration(
                            labelText: ta ? 'மருத்துவமனை பெயர்' : 'Hospital name',
                          ),
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? (ta ? 'தேவையான தகவல்' : 'This field is required')
                              : null,
                        );
                        return pair
                            ? Row(
                                children: [
                                  Expanded(child: relationship),
                                  const SizedBox(width: 16),
                                  Expanded(child: hospital),
                                ],
                              )
                            : Column(
                                children: [
                                  relationship,
                                  const SizedBox(height: 16),
                                  hospital,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final admitted = OutlinedButton.icon(
                          onPressed: () => _pickDate(true),
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(_admission == null
                              ? (ta ? 'சேர்க்கை தேதி' : 'Admission date')
                              : AppFormatters.date(_admission!)),
                        );
                        final discharged = OutlinedButton.icon(
                          onPressed: () => _pickDate(false),
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(_discharge == null
                              ? (ta ? 'வெளியேற்ற தேதி' : 'Discharge date')
                              : AppFormatters.date(_discharge!)),
                        );
                        return constraints.maxWidth >= 600
                            ? Row(
                                children: [
                                  Expanded(child: admitted),
                                  const SizedBox(width: 16),
                                  Expanded(child: discharged),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  admitted,
                                  const SizedBox(height: 12),
                                  discharged,
                                ],
                              );
                      },
                    ),
                    if (_discharge != null &&
                        _admission != null &&
                        _discharge!.isBefore(_admission!))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          ta
                              ? 'வெளியேற்ற தேதி சேர்க்கை தேதிக்கு முன் இருக்கக்கூடாது'
                              : 'Discharge date cannot be before admission date.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.error,
                              ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final claimed = TextFormField(
                          controller: _claimed,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: ta ? 'கோரிய தொகை (₹)' : 'Total claimed amount (₹)',
                          ),
                          validator: (value) {
                            final amount = _parseAmount(value ?? '');
                            return amount <= 0
                                ? (ta ? 'மொத்தத் தொகையை உள்ளிடவும்' : 'Enter the claimed amount')
                                : null;
                          },
                        );
                        final approved = TextFormField(
                          controller: _approved,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: ta
                                ? 'அனுமதித் தொகை (தெரிந்தால்)'
                                : 'Approved amount if known',
                          ),
                        );
                        return constraints.maxWidth >= 600
                            ? Row(
                                children: [
                                  Expanded(child: claimed),
                                  const SizedBox(width: 16),
                                  Expanded(child: approved),
                                ],
                              )
                            : Column(
                                children: [
                                  claimed,
                                  const SizedBox(height: 16),
                                  approved,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () => context.go(AppRoutes.newClaimIntro),
                          child: Text(ta ? 'பின்செல்' : 'Back'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _admission == null || _discharge == null
                              ? null
                              : _save,
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          iconAlignment: IconAlignment.end,
                          label: Text(ta
                              ? 'பாலிசி தகவலுக்குத் தொடர்க'
                              : 'Continue to Policy Info'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
