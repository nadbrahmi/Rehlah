import 'package:flutter/material.dart';

import '../../../../../core/content/care_cards_content.dart';
import '../../../../../core/utils/tr.dart';
import '../../../../../core/utils/user_session.dart';
import '../../../../../theme/rehlah_theme.dart';
import 'care_cards_screen.dart';

/// One tips card. The first screen is glanceable: a big header, three quick
/// tips and a call strip. Everything else sits behind "More details".
/// Draft example content only. Ratings stay on this screen.
class CareCardDetailScreen extends StatefulWidget {
  final String cardId;
  const CareCardDetailScreen({super.key, required this.cardId});

  @override
  State<CareCardDetailScreen> createState() => _CareCardDetailScreenState();
}

class _CareCardDetailScreenState extends State<CareCardDetailScreen> {
  bool? _helped; // null = not rated yet
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final card = CareCards.byId(widget.cardId);
    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Card not found')),
      );
    }
    final c = CardColors.of(card.accent);
    return Scaffold(
      backgroundColor: RColors.sand50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Row(children: [
              BackButton(onPressed: () => Navigator.of(context).maybePop()),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: RColors.saffron500.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text('Draft preview',
                    style: RText.small.copyWith(
                        fontWeight: FontWeight.w700, color: RColors.sand900)),
              ),
            ]),
            _header(card, c),
            const SizedBox(height: 14),
            for (final q in card.quick) _quickTip(q, c),
            const SizedBox(height: 6),
            _callStrip(card),
            const SizedBox(height: 14),
            _moreToggle(c),
            if (_more) ..._details(card, c),
            const SizedBox(height: 18),
            if (!card.safetyCritical) _ratingRow(),
            if (Tr.isAr(context)) ...[
              const SizedBox(height: 12),
              Text('المحتوى متاح بالإنجليزية حالياً.',
                  style: RText.small.copyWith(color: RColors.sand500)),
            ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Glanceable part ───────────────────────────────────────────────────────

  Widget _header(CareCard card, CardColors c) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
        decoration: BoxDecoration(
          color: c.soft,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration:
                const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Text(card.emoji, style: const TextStyle(fontSize: 44)),
          ),
          const SizedBox(height: 12),
          Text(card.shortTitle,
              textAlign: TextAlign.center,
              style: RText.h1.copyWith(color: RColors.sand950)),
        ]),
      );

  Widget _quickTip(QuickTip q, CardColors c) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          decoration: BoxDecoration(
            color: RColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.soft, width: 2),
          ),
          child: Row(children: [
            Text(q.emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(q.text,
                  style: RText.h3.copyWith(color: RColors.sand900)),
            ),
          ]),
        ),
      );

  Widget _callStrip(CareCard card) {
    final phone = UserSession().careTeamPhone.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RColors.clay100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('📞', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Tell your care team if',
                  style: RText.body.copyWith(
                      fontWeight: FontWeight.w800, color: RColors.clay700)),
            ),
          ]),
          const SizedBox(height: 8),
          ...card.callIf.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('•  ', style: RText.body),
                    Expanded(child: Text(t, style: RText.body)),
                  ],
                ),
              )),
          const SizedBox(height: 6),
          Text(
            phone.isEmpty
                ? 'Your clinic gives you the number.'
                : 'Care team: $phone',
            style: RText.small.copyWith(
                fontWeight: FontWeight.w700, color: RColors.clay700),
          ),
        ],
      ),
    );
  }

  Widget _moreToggle(CardColors c) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _more = !_more),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(_more ? 'Hide details' : 'More details',
                style: RText.body
                    .copyWith(fontWeight: FontWeight.w700, color: c.strong)),
            const SizedBox(width: 6),
            Icon(_more ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                color: c.strong),
            if (!_more) ...[
              const SizedBox(width: 10),
              Text('1 min', style: RText.small.copyWith(color: c.strong)),
            ],
          ]),
        ),
      );

  // ── Behind "More details" ─────────────────────────────────────────────────

  List<Widget> _details(CareCard card, CardColors c) => [
        const SizedBox(height: 14),
        _sectionTitle('💡', 'Why this happens'),
        ...card.commonNow.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(t, style: RText.body),
            )),
        const SizedBox(height: 10),
        _sectionTitle('✅', 'What many people find helps'),
        ...card.whatHelps.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: RText.body),
                  Expanded(child: Text(t, style: RText.body)),
                ],
              ),
            )),
        const SizedBox(height: 10),
        _sectionTitle('📚', 'Where this comes from'),
        _sourceLine(card),
        if (!card.safetyCritical && card.exampleTip != null) ...[
          const SizedBox(height: 12),
          _tipBox(card.exampleTip!),
        ],
        if (card.safetyCritical) ...[
          const SizedBox(height: 12),
          Text(
            'Safety cards are not rated or ranked. The clinical advisor '
            'signs this card, and your hospital sets its own limits.',
            style: RText.small.copyWith(color: RColors.sand700),
          ),
        ],
        if (!card.safetyCritical &&
            card.exampleTotal >= CareCards.minRatings) ...[
          const SizedBox(height: 12),
          Text(
            '${card.exampleHelped} of ${card.exampleTotal} patients found this '
            'helpful (example numbers for this preview)',
            style: RText.small.copyWith(color: RColors.sand500),
          ),
        ],
      ];

  Widget _sectionTitle(String emoji, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: RText.body.copyWith(
                    fontWeight: FontWeight.w800, color: RColors.sand900)),
          ),
        ]),
      );

  Widget _sourceLine(CareCard card) => InkWell(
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
                        style:
                            RText.body.copyWith(fontWeight: FontWeight.w700)),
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
              "Survivors' experience, not medical advice. Example tip.",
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

  // ── Rating, always visible and small ──────────────────────────────────────

  Widget _ratingRow() {
    if (_helped != null) {
      return Center(
        child: Text('Thank you 💛 This helps other patients.',
            style: RText.body.copyWith(color: RColors.sand700)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Did this help?', style: RText.body),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _emojiButton('👍', 'This helped', true)),
          const SizedBox(width: 10),
          Expanded(child: _emojiButton('👎', 'Not for me', false)),
        ]),
      ],
    );
  }

  Widget _emojiButton(String emoji, String label, bool value) => Semantics(
        button: true,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => setState(() => _helped = value),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: RColors.surface,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: RColors.sand200),
            ),
            child: Text('$emoji  ${value ? 'Helped' : 'Not for me'}',
                textAlign: TextAlign.center,
                style: RText.small.copyWith(fontWeight: FontWeight.w700)),
          ),
        ),
      );
}
