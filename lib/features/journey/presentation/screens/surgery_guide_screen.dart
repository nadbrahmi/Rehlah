import 'package:flutter/material.dart';

import '../../../../core/config/env.dart';
import '../../../../core/content/surgery_guide_content.dart';
import '../../../../core/content/what_to_expect_content.dart' show ContentStatus;
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/bracket_text.dart';
import '../../../../theme/rehlah_theme.dart';

/// Neutral guide to surgery and reconstruction choices after a breast cancer
/// diagnosis. It explains options and never recommends one.
class SurgeryGuideScreen extends StatelessWidget {
  const SurgeryGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pack = SurgeryGuideContent.pack;
    final isDraft = pack.status == ContentStatus.draft;

    // A draft is hidden from patients unless draft content is switched on.
    if (isDraft && !Env.showDraftContent) {
      return Scaffold(
        backgroundColor: RColors.sand50,
        appBar: _appBar(context),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            Tr.t(context, 'هذا الدليل غير متاح بعد.',
                'This guide is not available yet.'),
            style: RText.body,
          ),
        ),
      );
    }

    final careTeam = UserSession().careTeamPhone;

    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: _appBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (isDraft) ...[
            const Align(alignment: Alignment.centerLeft, child: DraftChip()),
            const SizedBox(height: 8),
          ],
          ...pack.intro.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BracketText(t, highlightBrackets: isDraft),
              )),
          const SizedBox(height: 8),
          _heading(context, 'الخيارات', 'The main options'),
          ...pack.options.map((o) => _optionCard(context, o, isDraft)),
          const SizedBox(height: 16),
          _heading(context, 'التوقيت', pack.timingTitle),
          ...pack.timing.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BracketText(t, highlightBrackets: isDraft),
              )),
          const SizedBox(height: 16),
          _heading(context, 'أسئلة لجراحك', 'Questions to ask your surgeon'),
          ...pack.askSurgeon.map((t) => _bullet(t, isDraft)),
          const SizedBox(height: 16),
          _heading(context, 'ما تحضره إلى الموعد', 'What to bring to the visit'),
          ...pack.bringToVisit.map((t) => _bullet(t, isDraft)),
          const SizedBox(height: 16),
          _heading(context, 'متى تتصلين بفريقك', 'When to contact your care team'),
          ...pack.whenToCall.map((t) => _bullet(t, isDraft)),
          const SizedBox(height: 16),
          _noticeBox(context, careTeam),
          const SizedBox(height: 16),
          _heading(context, 'المصادر', 'Sources'),
          ...pack.sources.map((t) => _bullet(t, false)),
          if (Tr.isAr(context)) ...[
            const SizedBox(height: 12),
            Text(
              'المحتوى متاح بالإنجليزية حالياً.',
              style: RText.small.copyWith(color: RColors.sand500),
            ),
          ],
        ],
      ),
    );
  }

  PreferredSizeWidget _appBar(BuildContext context) {
    return AppBar(
      backgroundColor: RColors.sand50,
      elevation: 0,
      foregroundColor: RColors.sand900,
      title: Text(
        Tr.t(context, 'دليل الجراحة وإعادة بناء الثدي',
            'Surgery and reconstruction guide'),
        style: RText.h3,
      ),
    );
  }

  Widget _heading(BuildContext context, String ar, String en) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(Tr.t(context, ar, en), style: RText.h2),
    );
  }

  Widget _bullet(String t, bool highlight) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: RText.small.copyWith(color: RColors.sand700)),
          Expanded(child: BracketText(t, highlightBrackets: highlight)),
        ],
      ),
    );
  }

  Widget _optionCard(BuildContext context, GuideOption o, bool isDraft) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: RColors.surface,
        borderRadius: RRadius.mdBR,
        border: Border.all(color: RColors.sand200, width: 0.8),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(o.title, style: RText.h3),
          children: [
            BracketText(o.summary, highlightBrackets: isDraft),
            const SizedBox(height: 10),
            _label(context, 'جيد أن تعرف', 'Good to know'),
            ...o.goodToKnow.map((t) => _bullet(t, isDraft)),
            const SizedBox(height: 6),
            _label(context, 'فكّر في', 'Think about'),
            ...o.thinkAbout.map((t) => _bullet(t, isDraft)),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String ar, String en) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        Tr.t(context, ar, en),
        style: RText.small.copyWith(
          fontWeight: FontWeight.w700,
          color: RColors.sand900,
        ),
      ),
    );
  }

  Widget _noticeBox(BuildContext context, String careTeamPhone) {
    final hasPhone = careTeamPhone.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RColors.sand100,
        borderRadius: RRadius.mdBR,
      ),
      child: Text(
        Tr.t(
          context,
          'هذا الدليل يشرح الخيارات ولا يحل محل نصيحة جراحك. اسأل فريقك قبل اتخاذ أي قرار.${hasPhone ? ' رقم فريقك: $careTeamPhone' : ''}',
          'This guide explains the options. It does not replace your surgeon\'s advice. Ask your team before you decide.${hasPhone ? ' Your care team: $careTeamPhone' : ''}',
        ),
        style: RText.small.copyWith(color: RColors.sand700, height: 1.5),
      ),
    );
  }
}
