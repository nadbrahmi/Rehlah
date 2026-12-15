import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/content/care_cards_content.dart';
import '../../../../../theme/rehlah_theme.dart';

/// Preview list of tips cards, grouped. Draft example content only.
class CareCardsScreen extends StatelessWidget {
  const CareCardsScreen({super.key});

  static const _titles = {
    CareCardGroup.food: 'Food and drink',
    CareCardGroup.activity: 'Activity',
    CareCardGroup.sideEffects: 'Side effects',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        title: Text('Tips for how you feel', style: RText.h3),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          const _PreviewBanner(),
          const SizedBox(height: 12),
          for (final g in CareCardGroup.values)
            if (CareCards.inGroup(g).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 12, 0, 8),
                child: Text(_titles[g]!.toUpperCase(), style: RText.eyebrow),
              ),
              for (final c in CareCards.inGroup(g)) _CardRow(card: c),
            ],
        ],
      ),
    );
  }
}

class _PreviewBanner extends StatelessWidget {
  const _PreviewBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RColors.saffron500.withValues(alpha: 0.15),
        borderRadius: RRadius.mdBR,
      ),
      child: Text(
        'Preview of a design idea. These cards are draft examples, not '
        'reviewed by a dietitian or the clinical advisor, and not for patients.',
        style: RText.small.copyWith(color: RColors.sand900),
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  final CareCard card;
  const _CardRow({required this.card});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: RRadius.mdBR,
        onTap: () => context.push('/care/cards/${card.id}'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RColors.surface,
            borderRadius: RRadius.mdBR,
            border: Border.all(color: RColors.sand200, width: 0.8),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.title,
                      style: RText.body.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(card.trigger,
                      style: RText.small.copyWith(color: RColors.sand500)),
                  const SizedBox(height: 6),
                  Text(
                    '${card.sources.length} sources · DRAFT'
                    '${card.safetyCritical ? ' · advisor signs' : ''}',
                    style: RText.small.copyWith(color: RColors.sand700),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: RColors.sand400),
          ]),
        ),
      ),
    );
  }
}
