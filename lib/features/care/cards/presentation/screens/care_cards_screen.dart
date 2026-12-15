import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/content/care_cards_content.dart';
import '../../../../../theme/rehlah_theme.dart';

/// Colours for each card accent: a soft background and a stronger tone.
class CardColors {
  final Color soft;
  final Color strong;
  const CardColors(this.soft, this.strong);

  static CardColors of(CardAccent a) {
    switch (a) {
      case CardAccent.plum:
        return const CardColors(RColors.plum100, RColors.plum700);
      case CardAccent.sky:
        return const CardColors(RColors.sky100, RColors.sky500);
      case CardAccent.sage:
        return const CardColors(RColors.sage100, RColors.sage700);
    }
  }
}

/// Preview of the tips cards: big colourful tiles. Tap one for the details.
/// Draft example content only.
class CareCardsScreen extends StatelessWidget {
  const CareCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        title: Text('How are you feeling?', style: RText.h3),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: _DraftChip()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          for (final c in CareCards.all) _Tile(card: c),
        ],
      ),
    );
  }
}

class _DraftChip extends StatelessWidget {
  const _DraftChip();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: RColors.saffron500.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text('Draft preview',
            style: RText.small
                .copyWith(fontWeight: FontWeight.w700, color: RColors.sand900)),
      );
}

class _Tile extends StatelessWidget {
  final CareCard card;
  const _Tile({required this.card});

  @override
  Widget build(BuildContext context) {
    final c = CardColors.of(card.accent);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Semantics(
        button: true,
        label: '${card.shortTitle}. ${card.quick.length} quick tips.',
        excludeSemantics: true,
        child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.push('/care/cards/${card.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Text(card.emoji, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.shortTitle,
                      style: RText.h2.copyWith(color: RColors.sand950)),
                  const SizedBox(height: 4),
                  Text(card.quick.map((q) => q.emoji).join('  '),
                      style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 2),
                  Text('3 quick tips · 30 seconds',
                      style: RText.small.copyWith(color: RColors.sand700)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: c.strong),
          ]),
        ),
      ),
      ),
    );
  }
}
