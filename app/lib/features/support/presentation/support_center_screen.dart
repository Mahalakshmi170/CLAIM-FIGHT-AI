import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../features/shared/data/mock_repository.dart';
import '../../../l10n/app_localizations.dart';

/// S12 - Help and support center.
class SupportCenterScreen extends ConsumerWidget {
  const SupportCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final faqs = ta
        ? const [
            ('Claim Fight AI என்ன உதவும்?', 'நிராகரிப்பு காரணத்தைப் புரிந்துகொள்ள, ஆவணங்களைத் தொகுக்க மற்றும் மேல்முறையீட்டுக் கடிதத்தை தயாரிக்க உதவுகிறது.'),
            ('இது காப்பீட்டு ஒப்புதல் உத்தரவாதம் அளிக்குமா?', 'இல்லை. இது தயாரிப்பு முழுமை மற்றும் ஆதார அமைப்பை மட்டுமே மதிப்பிடுகிறது.'),
            ('என் ஆவணங்கள் பாதுகாப்பாக உள்ளனவா?', 'மாதிரி கட்டத்தில் வெளிப்படையாகக் குறிக்கப்பட்ட செயற்கை தரவு மட்டும் பயன்படுத்தப்படுகிறது. வெளிப்புற சேவைக்கான இணைப்பு இன்னும் கட்டமைக்கப்படவில்லை.'),
          ]
        : const [
            ('What does Claim Fight AI help with?', 'It helps explain a rejection, organise evidence, verify source clauses, and prepare a structured appeal draft.'),
            ('Does it guarantee claim approval?', 'No. It measures preparation completeness and provides document-assistance only.'),
            ('Are my documents secure?', 'This demo uses clearly labelled synthetic records. External encrypted storage and backend access controls remain to be connected.'),
          ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'உதவி & ஆதரவு மையம்' : 'Help & Support',
                subtitle: l10n.assistanceOnlyShort,
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.support_agent_outlined, color: AppColors.secondaryBlue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ta
                            ? 'ஆவணப் பிரச்சினைகள், பயன்பாட்டு வழிகாட்டல் மற்றும் தனியுரிமை குறித்த கேள்விகளுக்கான பதில்கள் கீழே உள்ளன.'
                            : 'Find answers about document issues, workflow guidance, privacy, and the limits of AI-assisted appeal preparation below.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final faq in faqs)
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    title: Text(faq.$1),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [Text(faq.$2)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
