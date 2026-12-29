import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../shared/data/mock_repository.dart';

class RejectionInformationScreen extends ConsumerStatefulWidget {
  const RejectionInformationScreen({super.key});

  @override
  ConsumerState<RejectionInformationScreen> createState() =>
      _RejectionInformationScreenState();
}

class _RejectionInformationScreenState
    extends ConsumerState<RejectionInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reason;
  late final TextEditingController _rejectedAmount;
  late final TextEditingController _reference;
  DateTime? _rejectionDate;
  bool _unknown = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(newClaimDraftProvider);
    _reason = TextEditingController(text: draft.rejectionReason);
    _rejectedAmount = TextEditingController(
      text: draft.rejectedAmount == 0 ? '' : '${draft.rejectedAmount}',
    );
    _reference = TextEditingController(text: draft.insurerReference);
    _rejectionDate = draft.rejectionDate;
    _unknown = draft.unknownRejectionWording;
  }

  @override
  void dispose() {
    _reason.dispose();
    _rejectedAmount.dispose();
    _reference.dispose();
    super.dispose();
  }

  int _parseAmount(String value) =>
      int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _rejectionDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) setState(() => _rejectionDate = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_rejectionDate == null) return;
    final draft = ref.read(newClaimDraftProvider);
    draft.rejectionDate = _rejectionDate;
    draft.rejectedAmount = _parseAmount(_rejectedAmount.text);
    draft.rejectionReason = _unknown ? '' : _reason.text.trim();
    draft.insurerReference = _reference.text.trim();
    draft.unknownRejectionWording = _unknown;
    ref.read(newClaimDraftProvider.notifier).update(draft);
    context.go(AppRoutes.newClaimReview);
  }

  @override
  Widget build(BuildContext context) {
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.newClaimPolicy),
        ),
        title: Text(ta ? 'படி 3 / 3' : 'Step 3 of 3'),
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
                      ta ? 'நிராகரிப்பு தகவல்' : 'Rejection Information',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.primaryNavy,
                          ),
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final date = OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(_rejectionDate == null
                              ? (ta ? 'நிராகரிப்பு தேதி' : 'Rejection date')
                              : AppFormatters.date(_rejectionDate!)),
                        );
                        final amount = TextFormField(
                          controller: _rejectedAmount,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: ta ? 'நிராகரித்த தொகை (₹)' : 'Rejected amount (₹)',
                          ),
                          validator: (value) => _parseAmount(value ?? '') <= 0
                              ? (ta ? 'நிராகரித்த தொகையை உள்ளிடவும்' : 'Enter rejected amount')
                              : null,
                        );
                        return constraints.maxWidth >= 600
                            ? Row(
                                children: [
                                  Expanded(child: date),
                                  const SizedBox(width: 16),
                                  Expanded(child: amount),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  date,
                                  const SizedBox(height: 16),
                                  amount,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _reason,
                      enabled: !_unknown,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: ta ? 'கூறப்பட்ட நிராகரிப்பு காரணம்' : 'Stated rejection reason',
                      ),
                      validator: (value) {
                        if (_unknown) return null;
                        return (value?.trim().isEmpty ?? true)
                            ? (ta ? 'காரணத்தை உள்ளிடவும் அல்லது தெரியாததாக குறிக்கவும்' : 'Enter a reason or mark it unknown')
                            : null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _reference,
                      decoration: InputDecoration(
                        labelText: ta
                            ? 'காப்பீட்டாளர் / TPA குறிப்பு எண் (விருப்பம்)'
                            : 'Insurer / TPA reference number (optional)',
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _unknown,
                      onChanged: (value) => setState(() => _unknown = value ?? false),
                      title: Text(
                        ta
                            ? 'காரணத்தை அடுத்ததாக நிராகரிப்பு கடிதத்தைப் பதிவேற்றி எடுக்க வேண்டும்'
                            : 'I will upload the rejection letter next so the exact wording can be extracted',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () => context.go(AppRoutes.newClaimPolicy),
                          child: Text(ta ? 'பின்செல்' : 'Back'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _rejectionDate == null ? null : _save,
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          iconAlignment: IconAlignment.end,
                          label: Text(ta ? 'கோரிக்கை விவரங்களை மதிப்பாய்வு செய்' : 'Review Claim Details'),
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
