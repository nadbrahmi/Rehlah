import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/content/care_cards_content.dart';
import '../../../../../core/utils/user_session.dart';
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
      case CardAccent.teal:
        return const CardColors(RColors.teal100, RColors.teal700);
      case CardAccent.saffron:
        return const CardColors(RColors.saffron100, RColors.saffron700);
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
      body: Builder(builder: (context) {
        final s = UserSession();
        final ids = CareCards.idsFor(
          monitoring: s.isMonitoring,
          protocol: s.protocol,
          day: s.dayInCycle,
          taxolPhase: s.isTaxolPhase,
          nadir: s.isNadirWindow,
          nadirSoon: s.isNadirApproaching,
        );
        final now = [
          for (final id in ids)
            if (CareCards.byId(id) != null) CareCards.byId(id)!,
        ];
        final rest = CareCards.all.where((c) => !ids.contains(c.id)).toList();
        final where = s.isMonitoring
            ? 'After treatment'
            : '${s.protocol.name.toUpperCase()} · Cycle ${s.currentCycle} · Day ${s.dayInCycle}';
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Text('For you now', style: RText.h2),
            const SizedBox(height: 2),
            Text(where, style: RText.small.copyWith(color: RColors.sand700)),
            const SizedBox(height: 12),
            for (final c in now) _Tile(card: c),
            const SizedBox(height: 8),
            Text('More tips', style: RText.h3),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final c in rest) _Chip(card: c)],
            ),
          ],
        );
      }),
    );
  }
}

class _Chip extends StatelessWidget {
  final CareCard card;
  const _Chip({required this.card});

  @override
  Widget build(BuildContext context) {
    final c = CardColors.of(card.accent);
    return Semantics(
      button: true,
      label: card.shortTitle,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => context.push('/care/cards/${card.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(card.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(card.shortTitle,
                style: RText.small.copyWith(
                    fontWeight: FontWeight.w700, color: RColors.sand950)),
          ]),
        ),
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
                  Text(
                      helpfulPercent(card) != null
                          ? '👍 ${helpfulPercent(card)}% found this helpful'
                          : card.safetyCritical
                              ? '🔒 Safety card'
                              : '3 quick tips · 30 seconds',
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

/// Percent of example ratings that found a card helpful, or null.
int? helpfulPercent(CareCard c) =>
    CareCards.showsRatings(c) ? (100 * c.exampleHelped / c.exampleTotal).round() : null;

/// "Found this helpful" summary for one card: patients and survivors.
/// Example numbers only. Never shown on safety cards.
class HelpfulSummary extends StatelessWidget {
  final CareCard card;
  const HelpfulSummary({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final c = CardColors.of(card.accent);
    if (card.safetyCritical) {
      return _box(
        c,
        [
          Text('🔒  Safety card: not rated or ranked',
              style: RText.small.copyWith(
                  fontWeight: FontWeight.w700, color: RColors.sand900)),
          Text('Your hospital and the clinical advisor sign it.',
              style: RText.small.copyWith(color: RColors.sand700)),
        ],
      );
    }
    final pct = helpfulPercent(card);
    if (pct == null) {
      return _box(c, [
        Text('🌱  Too few ratings to show yet',
            style: RText.small.copyWith(
                fontWeight: FontWeight.w700, color: RColors.sand900)),
        Text('Be one of the first to tell us if it helped.',
            style: RText.small.copyWith(color: RColors.sand700)),
      ]);
    }
    return _box(c, [
      Text('👍  $pct% of ${card.exampleTotal} people found this helpful',
          style: RText.body.copyWith(
              fontWeight: FontWeight.w800, color: RColors.sand950)),
      if (card.exampleSurvTotal > 0)
        Text(
            '🌟  Survivors: ${card.exampleSurvHelped} of ${card.exampleSurvTotal} found it helpful',
            style: RText.small.copyWith(color: RColors.sand900)),
      Text('Example numbers for this preview',
          style: RText.small.copyWith(color: RColors.sand500)),
    ]);
  }

  Widget _box(CardColors c, List<Widget> lines) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.soft, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines.length; i++) ...[
              if (i > 0) const SizedBox(height: 2),
              lines[i],
            ],
          ],
        ),
      );
}
