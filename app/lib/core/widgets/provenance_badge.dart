import 'package:flutter/material.dart';

import '../../features/shared/domain/models.dart';
import '../../l10n/app_localizations.dart';
import 'status_pill.dart';

/// Visually distinguishes synthetic demo records, extracted PDF facts,
/// AI suggestions, and user-entered values.
class ProvenanceBadge extends StatelessWidget {
  const ProvenanceBadge({
    super.key,
    required this.provenance,
  });

  final DataProvenance provenance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (provenance) {
      DataProvenance.syntheticDemo => StatusPill(
          label: l10n.demoDataBadge,
          tone: StatusPillTone.warning,
        ),
      DataProvenance.extractedFact => StatusPill(
          label: l10n.verifiedPdfBadge,
          tone: StatusPillTone.success,
          icon: Icons.check_circle_outline,
        ),
      DataProvenance.aiSuggestion => StatusPill(
          label: l10n.aiSuggestedBadge,
          tone: StatusPillTone.info,
          icon: Icons.auto_awesome_outlined,
        ),
      DataProvenance.userEntered => StatusPill(
          label: l10n.userEnteredBadge,
          tone: StatusPillTone.neutral,
        ),
    };
  }
}
