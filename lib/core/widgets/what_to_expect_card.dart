import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/rehlah_theme.dart';
import '../config/env.dart';
import '../content/what_to_expect_content.dart';
import '../utils/tr.dart';
import '../utils/user_session.dart';

/// "What to expect today": the card for the patient's regimen and cycle day.
///
/// Shows nothing when there is no content for the regimen, when the day has no
/// card, or when the pack is still a draft and SHOW_DRAFT_CONTENT is not set.
/// The care team number is always shown, never inferred from symptoms.
class WhatToExpectCard extends StatelessWidget {
  const WhatToExpectCard({super.key});

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    if (session.treatmentPhase != 'In chemotherapy') {
      return const SizedBox.shrink();
    }

    final pack = WhatToExpectContent.packFor(
      session.protocol,
      isTaxolPhase: session.isTaxolPhase,
    );
    if (pack == null) return const SizedBox.shrink();

    final isDraft = pack.status == ContentStatus.draft;
    if (isDraft && !Env.showDraftContent) return const SizedBox.shrink();

    final card = pack.cardForDay(session.dayInCycle);
    if (card == null) return const SizedBox.shrink();

    final cycleNote = pack.noteForCycle(session.currentCycle);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RColors.surface,
        borderRadius: RRadius.mdBR,
        border: Border.all(color: RColors.sand200, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                Tr.t(context, 'ماذا تتوقع اليوم', 'WHAT TO EXPECT TODAY'),
                style: RText.eyebrow,
              ),
            ),
            if (isDraft) _draftChip(),
          ]),
          const SizedBox(height: 6),
          Text(
            '${pack.regimen} · ${Tr.t(context, 'الدورة', 'Cycle')} '
            '${session.currentCycle} · ${card.dayLabel}',
            style: RText.small.copyWith(color: RColors.sand500),
          ),
          const SizedBox(height: 2),
          Text(card.title, style: RText.h3),
          const SizedBox(height: 8),
          ...card.commonNow.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _text(t, isDraft),
              )),
          if (cycleNote != null) ...[
            const SizedBox(height: 2),
            _text(cycleNote, isDraft, muted: true),
          ],
          if (card.whatHelps.isNotEmpty) ...[
            const SizedBox(height: 10),
            _sectionLabel(Tr.t(context, 'ما قد يساعد', 'What can help')),
            ...card.whatHelps.map((t) => _bullet(t, isDraft)),
          ],
          const SizedBox(height: 10),
          _callIfBox(context, card, isDraft),
          const SizedBox(height: 10),
          _careTeamBox(context, session.careTeamPhone),
          if (Tr.isAr(context)) ...[
            const SizedBox(height: 8),
            Text(
              'المحتوى متاح بالإنجليزية حالياً.',
              style: RText.small.copyWith(color: RColors.sand500),
            ),
          ],
        ],
      ),
    );
  }

  // ── Pieces ─────────────────────────────────────────────────────────────────

  Widget _draftChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: RColors.saffron500.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        'DRAFT · not approved',
        style: RText.small.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 11,
          color: RColors.sand900,
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label,
        style: RText.small.copyWith(
          fontWeight: FontWeight.w700,
          color: RColors.sand900,
        ),
      ),
    );
  }

  Widget _bullet(String t, bool highlightBrackets) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: RText.small.copyWith(color: RColors.sand700)),
          Expanded(child: _text(t, highlightBrackets)),
        ],
      ),
    );
  }

  Widget _callIfBox(BuildContext context, ExpectCard card, bool isDraft) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RColors.clay100,
        borderRadius: RRadius.mdBR,
        border: Border.all(
          color: RColors.clay500.withValues(alpha: 0.3),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Tr.t(context, 'اتصل بفريق الرعاية إذا', 'Call your care team if'),
            style: RText.small.copyWith(
              fontWeight: FontWeight.w700,
              color: RColors.clay500,
            ),
          ),
          const SizedBox(height: 6),
          ...card.callIf.map((t) => _bullet(t, isDraft)),
        ],
      ),
    );
  }

  Widget _careTeamBox(BuildContext context, String phone) {
    final hasPhone = phone.trim().isNotEmpty;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Tr.t(context, 'اتصل بفريق الرعاية', 'Call your care team'),
                style: RText.body.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hasPhone
                    ? phone
                    : Tr.t(
                        context,
                        'لم يتم إضافة رقم فريق الرعاية بعد. اطلب الرقم من العيادة.',
                        'Your care team number is not set up yet. Ask your clinic for it.',
                      ),
                style: RText.small.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        if (hasPhone)
          IconButton(
            tooltip: Tr.t(context, 'نسخ الرقم', 'Copy number'),
            icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 20),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: phone));
              if (context.mounted) {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(Tr.t(context, 'تم نسخ الرقم', 'Number copied')),
                  ),
                );
              }
            },
          ),
      ]),
    );
  }

  /// Body text. In draft mode, [bracketed] hospital items are highlighted so
  /// the advisor can see what still has to be confirmed.
  Widget _text(String t, bool highlightBrackets, {bool muted = false}) {
    final base = RText.small.copyWith(
      color: muted ? RColors.sand500 : RColors.sand700,
      height: 1.55,
    );
    if (!highlightBrackets) return Text(t, style: base);

    final spans = <TextSpan>[];
    final re = RegExp(r'\[[^\]]+\]');
    var last = 0;
    for (final m in re.allMatches(t)) {
      if (m.start > last) {
        spans.add(TextSpan(text: t.substring(last, m.start)));
      }
      spans.add(TextSpan(
        text: m.group(0),
        style: TextStyle(
          backgroundColor: RColors.saffron500.withValues(alpha: 0.35),
        ),
      ));
      last = m.end;
    }
    if (last < t.length) spans.add(TextSpan(text: t.substring(last)));
    return RichText(text: TextSpan(style: base, children: spans));
  }
}
