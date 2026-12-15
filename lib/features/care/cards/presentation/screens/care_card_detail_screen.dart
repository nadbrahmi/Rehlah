import 'package:flutter/material.dart';

import '../../../../../core/content/care_cards_content.dart';
import '../../../../../core/utils/tr.dart';
import '../../../../../core/utils/user_session.dart';
import '../../../../../theme/rehlah_theme.dart';

/// One tips card with its sources, a "did this help" rating and an example
/// survivor tip. Draft example content only. Ratings stay on this screen.
class CareCardDetailScreen extends StatefulWidget {
  final String cardId;
  const CareCardDetailScreen({super.key, required this.cardId});

  @override
  State<CareCardDetailScreen> createState() => _CareCardDetailScreenState();
}

class _CareCardDetailScreenState extends State<CareCardDetailScreen> {
  bool? _helped; // null = not rated yet

  @override
  Widget build(BuildContext context) {
    final card = CareCards.byId(widget.cardId);
    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Card not found')),
      );
    }
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        children: [
          _chip('DRAFT · example, not reviewed'),
          const SizedBox(height: 8),
          Text(card.title, style: RText.h2),
          const SizedBox(height: 4),
          Text(card.trigger,
              style: RText.small.copyWith(color: RColors.sand500)),
          const SizedBox(height: 14),
          ...card.commonNow.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(t, style: RText.body),
              )),
          const SizedBox(height: 10),
          _label('What many people find helps'),
          ...card.whatHelps.map(_bullet),
          const SizedBox(height: 12),
          _callIfBox(card),
          const SizedBox(height: 10),
          _careTeamBox(),
          const SizedBox(height: 16),
          _sourceLine(context, card),
          const SizedBox(height: 16),
          if (card.safetyCritical) _noRatingNote() else ...[
            _ratingBox(card),
            if (card.exampleTip != null) ...[
              const SizedBox(height: 12),
              _tipBox(card.exampleTip!),
            ],
          ],
          if (Tr.isAr(context)) ...[
            const SizedBox(height: 12),
            Text('المحتوى متاح بالإنجليزية حالياً.',
                style: RText.small.copyWith(color: RColors.sand500)),
          ],
        ],
      ),
    );
  }

  // ── Pieces ─────────────────────────────────────────────────────────────────

  Widget _chip(String t) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: RColors.saffron500.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(t,
              style: RText.small.copyWith(
                  fontWeight: FontWeight.w700, color: RColors.sand900)),
        ),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t,
            style: RText.small
                .copyWith(fontWeight: FontWeight.w700, color: RColors.sand900)),
      );

  Widget _bullet(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  ', style: RText.body),
            Expanded(child: Text(t, style: RText.body)),
          ],
        ),
      );

  Widget _callIfBox(CareCard card) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: RColors.clay100,
          borderRadius: RRadius.mdBR,
          border: Border.all(
              color: RColors.clay500.withValues(alpha: 0.3), width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Call your care team if',
                style: RText.small.copyWith(
                    fontWeight: FontWeight.w700, color: RColors.clay500)),
            const SizedBox(height: 6),
            ...card.callIf.map(_bullet),
          ],
        ),
      );

  Widget _careTeamBox() {
    final phone = UserSession().careTeamPhone.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: RColors.teal700,
        borderRadius: RRadius.mdBR,
      ),
      child: Row(children: [
        const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            phone.isEmpty
                ? 'Call your care team. Your clinic gives you the number.'
                : 'Call your care team: $phone',
            style: RText.body
                .copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ]),
    );
  }

  Widget _sourceLine(BuildContext context, CareCard card) {
    return InkWell(
      borderRadius: RRadius.mdBR,
      onTap: () => _showSources(context, card),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: RColors.surface,
          borderRadius: RRadius.mdBR,
          border: Border.all(color: RColors.sand200, width: 0.8),
        ),
        child: Row(children: [
          const Icon(Icons.menu_book_outlined,
              size: 18, color: RColors.sand700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Based on: ${card.sources.first.publisher} and '
              '${card.sources.length - 1} more · Reviewer: not yet reviewed',
              style: RText.small.copyWith(color: RColors.sand700),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: RColors.sand400),
        ]),
      ),
    );
  }

  void _showSources(BuildContext context, CareCard card) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('Sources for this card', style: RText.h3),
            const SizedBox(height: 4),
            Text(
              'Facts are paraphrased from these public sources and rewritten. '
              'This is general information, not medical advice.',
              style: RText.small.copyWith(color: RColors.sand500),
            ),
            const SizedBox(height: 12),
            for (final s in card.sources)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title,
                        style: RText.body.copyWith(fontWeight: FontWeight.w700)),
                    Text('${s.publisher} · ${s.year}',
                        style: RText.small.copyWith(color: RColors.sand700)),
                    Text(s.where,
                        style: RText.small.copyWith(color: RColors.sand500)),
                  ],
                ),
              ),
            const Divider(),
            Text('Reviewed by: not yet reviewed (draft example)',
                style: RText.small.copyWith(color: RColors.sand700)),
            Text('Clinical advisor sign-off: pending',
                style: RText.small.copyWith(color: RColors.sand700)),
          ],
        ),
      ),
    );
  }

  Widget _ratingBox(CareCard card) {
    final showCounts = card.exampleTotal >= CareCards.minRatings;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RColors.surface,
        borderRadius: RRadius.mdBR,
        border: Border.all(color: RColors.sand200, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Did this help?',
              style: RText.body.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (_helped == null)
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => setState(() => _helped = true),
                      child: const Text('This helped'))),
              const SizedBox(width: 10),
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => setState(() => _helped = false),
                      child: const Text('Not for me'))),
            ])
          else
            Text(
              _helped!
                  ? 'Thank you. Your answer helps us improve this card.'
                  : 'Thank you. We will use your answer to improve this card.',
              style: RText.small.copyWith(color: RColors.sand700),
            ),
          if (showCounts) ...[
            const SizedBox(height: 10),
            Text(
              '${card.exampleHelped} of ${card.exampleTotal} patients found '
              'this helpful (example numbers for this preview)',
              style: RText.small.copyWith(color: RColors.sand500),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tipBox(SurvivorTip tip) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: RColors.plum100,
          borderRadius: RRadius.mdBR,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("A survivor's tip",
                style: RText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('"${tip.text}"', style: RText.body),
            const SizedBox(height: 6),
            Text(
              "Survivors' experience, not medical advice. Example tip, "
              'reviewed by our team before it is shown.',
              style: RText.small.copyWith(color: RColors.sand700),
            ),
            const SizedBox(height: 8),
            const OutlinedButton(
              onPressed: null,
              child: Text('Ask a survivor (coming later)'),
            ),
          ],
        ),
      );

  Widget _noRatingNote() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: RColors.surface,
          borderRadius: RRadius.mdBR,
          border: Border.all(color: RColors.sand200, width: 0.8),
        ),
        child: Text(
          'Safety cards are not rated or ranked. The clinical advisor signs '
          'this card, and your hospital sets its own limits.',
          style: RText.small.copyWith(color: RColors.sand700),
        ),
      );
}
