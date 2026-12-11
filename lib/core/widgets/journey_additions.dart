import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../config/env.dart';
import '../content/guide_videos.dart';
import '../content/journey_plans.dart';
import '../content/what_to_expect_content.dart' show ContentStatus;
import '../utils/tr.dart';
import '../utils/user_session.dart';
import '../../theme/rehlah_theme.dart';
import 'bracket_text.dart';
import 'journey_widgets.dart';

// Additions to existing screens. Nothing here replaces a screen: each widget
// is placed inside one, and only shown when UserSession.surgeryJourneyActive.

/// Index of the current step for the patient's plan.
int journeyCurrentIndex(UserSession s, ReconPlan plan) {
  if (s.journeyStep >= 0) return s.journeyStep.clamp(0, plan.steps.length - 1);
  return JourneyPlans.startIndex(plan.id, s.journeyStage);
}

bool _isEarly(UserSession s) =>
    s.journeyStage == 'new' || s.journeyStage == 'deciding';

/// Home: "Your next step", placed under the phase banner.
class JourneyNextStepCard extends StatelessWidget {
  const JourneyNextStepCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = UserSession();
    final plan = JourneyPlans.byId(s.reconPlan);
    final early = _isEarly(s) || plan == null || plan.id == 'undecided';
    final step = plan == null ? null : plan.steps[journeyCurrentIndex(s, plan)];
    final title = early
        ? Tr.t(context, 'افهمي خياراتك', 'Understand your options')
        : step!.title;
    final sub = early
        ? Tr.t(context, 'دليل قصير عن خيارات الجراحة وإعادة البناء.',
            'A short guide to surgery and reconstruction choices.')
        : step!.desc;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        JCard(
          margin: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(Tr.t(context, 'خطوتك التالية', 'YOUR NEXT STEP'),
                  style: RText.eyebrow),
              if (JourneyContent.status == ContentStatus.draft) ...[
                const SizedBox(width: 8),
                const DraftChip(),
              ],
            ]),
            const SizedBox(height: 4),
            Text(title, style: RText.h3),
            const SizedBox(height: 2),
            BracketText(sub,
                highlightBrackets: Env.showDraftContent, muted: true),
            const SizedBox(height: 12),
            JButton(
              early
                  ? Tr.t(context, 'افتحي الدليل', 'Open the guide')
                  : Tr.t(context, 'شاهدي خطتي', 'See my plan'),
              onTap: () {
                if (early) {
                  s.markJourneyDone('learn');
                  context.push('/journey/surgery-guide');
                } else {
                  context.go('/my-health/journey');
                }
              },
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => context.push(
                  early ? '/journey/what-matters' : '/journey/follow-up'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      early
                          ? Tr.t(context, 'ما الذي يهمك', 'What matters to you')
                          : Tr.t(context, 'فحوصاتك ومواعيد المتابعة', 'Your check-ups'),
                      style: RText.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: RColors.sand500),
                ]),
              ),
            ),
          ]),
        ),
        if (_isEarly(s))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: JComfort(
              headline: Tr.t(context, 'ليس عليك أن تقرري اليوم.',
                  'You do not have to decide today.'),
              body: Tr.t(context, 'خطوة صغيرة في كل مرة تكفي.',
                  'One small step at a time is enough.'),
            ),
          ),
      ]),
    );
  }
}

/// Connect: a comfort card above the moderation notice.
class JourneyComfortCard extends StatelessWidget {
  const JourneyComfortCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: InkWell(
        onTap: () => context.push('/journey/support'),
        borderRadius: RRadius.mdBR,
        child: JComfort(
          headline: Tr.t(context, 'كيفما تشعرين اليوم فلا بأس.',
              'However you feel today is okay.'),
          body: Tr.t(
              context,
              'قلقة أو غير متأكدة أو مرهقة: كثيرون يشعرون هكذا. فريقك على بعد مكالمة. كيف حالك اليوم؟',
              'Worried, unsure or overwhelmed: many people feel this way. Your care team is a call away. How are you today?'),
        ),
      ),
    );
  }
}

/// My Health > Journey: her plan, in the existing Treatment path position.
class JourneyPlanSection extends StatelessWidget {
  const JourneyPlanSection({super.key});

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    final plan = JourneyPlans.byId(session.reconPlan);
    if (plan == null) return const SizedBox.shrink();
    final cur = journeyCurrentIndex(session, plan);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: RColors.teal700, borderRadius: RRadius.lgBR),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Tr.t(context, 'أنتِ في', 'You are in'),
                style: RText.small.copyWith(color: RColors.teal100)),
            const SizedBox(height: 2),
            Text(plan.steps[cur].title,
                style: RText.h2.copyWith(color: Colors.white)),
            const SizedBox(height: 4),
            Text(plan.title,
                style: RText.small.copyWith(color: RColors.teal100)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Text(Tr.t(context, 'مسارك', 'YOUR PLAN'), style: RText.eyebrow),
          if (JourneyContent.status == ContentStatus.draft) ...[
            const SizedBox(width: 8),
            const DraftChip(),
          ],
        ]),
        _dateRow(context, session),
        InkWell(
          onTap: () => context.push('/journey/tell-more'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(Tr.t(context, 'غيّري وضعي', 'Change my situation'),
                style: RText.small.copyWith(
                    fontWeight: FontWeight.w700, color: RColors.teal700)),
          ),
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < plan.steps.length; i++)
          _StepRow(
            step: plan.steps[i],
            state: i < cur ? _S.done : (i == cur ? _S.current : _S.upcoming),
            last: i == plan.steps.length - 1,
            onHere: () => session.updateJourney(step: i),
          ),
        const SizedBox(height: 14),
        Text(Tr.t(context, 'أدوات لهذه الخطة', 'TOOLS FOR YOUR PLAN'),
            style: RText.eyebrow),
        const SizedBox(height: 8),
        JTile(
          title: Tr.t(context, 'دليل الجراحة وإعادة البناء',
              'Surgery and reconstruction guide'),
          subtitle: Tr.t(context, 'الخيارات والتوقيت وأسئلة لجراحك',
              'Options, timing and questions to ask'),
          draft: true,
          onTap: () {
            session.markJourneyDone('learn');
            context.push('/journey/surgery-guide');
          },
        ),
        JTile(
          title: Tr.t(context, 'ما الذي يهمك', 'What matters to you'),
          subtitle: Tr.t(context, 'أسئلة لجراحك. لا يختار عنك.',
              'Questions for your surgeon. It does not choose for you.'),
          onTap: () => context.push('/journey/what-matters'),
        ),
        if (session.hospitalName.isNotEmpty)
          JTile(
            title: Tr.t(context, 'أخصائيو مستشفاك', 'Specialists at your hospital'),
            subtitle: Tr.t(context, 'قائمة يضعها مستشفاك. ليست ترتيباً.',
                'Listed by your hospital. Not a ranking.'),
            onTap: () => context.push('/journey/specialists'),
          ),
        JTile(
          title: Tr.t(context, 'فحوصاتك ومواعيد المتابعة', 'Your check-ups'),
          subtitle: Tr.t(context, 'زيارات وفحوصات حدّدها فريقك',
              'Visits and scans your team has set'),
          onTap: () => context.push('/journey/follow-up'),
        ),
        const SizedBox(height: 4),
        Text(
          Tr.t(
            context,
            'هذا هو المسار المعتاد لخطتك. خطة جراحك تأتي أولاً. إذا أوصى فريقك بعلاج إضافي، ستتغير رحلتك.',
            'This is the usual path for this plan. Your surgeon\'s plan comes first. If your team recommends more treatment, your journey will change.',
          ),
          style: RText.small.copyWith(color: RColors.sand500, height: 1.5),
        ),
        const SizedBox(height: 16),
        // Survivorship stays visible at the bottom of the journey.
        JCard(
          color: RColors.sand100,
          child: Text(
            Tr.t(context, 'علامات النجاة 🌟 تظهر هنا بعد اكتمال علاجك.',
                'Your survivorship milestones 🌟 appear here once your treatment is complete.'),
            style: RText.small.copyWith(color: RColors.sand700, height: 1.4),
          ),
        ),
      ]),
    );
  }

  Widget _dateRow(BuildContext context, UserSession s) {
    final d = s.surgeryDate;
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: d ?? now,
          firstDate: DateTime(now.year - 1),
          lastDate: DateTime(now.year + 3),
        );
        if (picked != null) s.updateJourney(surgeryDate: picked);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const Icon(Icons.event_rounded, size: 18, color: RColors.teal700),
          const SizedBox(width: 8),
          Text(
            d == null
                ? Tr.t(context, 'حدّدي موعد جراحتك', 'Set my surgery date')
                : '${Tr.t(context, 'جراحتك', 'Surgery')}: ${DateFormat('d MMM yyyy').format(d)}',
            style: RText.small.copyWith(
                fontWeight: FontWeight.w600, color: RColors.teal700),
          ),
        ]),
      ),
    );
  }
}

enum _S { done, current, upcoming }

class _StepRow extends StatelessWidget {
  final JourneyStep step;
  final _S state;
  final bool last;
  final VoidCallback onHere;

  const _StepRow({
    required this.step,
    required this.state,
    required this.last,
    required this.onHere,
  });

  @override
  Widget build(BuildContext context) {
    final cur = state == _S.current;
    final Widget dot;
    switch (state) {
      case _S.done:
        dot = _circle(RColors.teal100, const Icon(Icons.check_rounded, size: 14, color: RColors.teal700));
        break;
      case _S.current:
        dot = _circle(RColors.teal700, const Icon(Icons.circle, size: 6, color: Colors.white));
        break;
      case _S.upcoming:
        dot = Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: RColors.sand100,
            border: Border.all(color: RColors.sand300, width: 1.5),
          ),
        );
        break;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cur ? RColors.teal50 : Colors.transparent,
        borderRadius: RRadius.mdBR,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          dot,
          if (!last)
            Container(width: 2, height: 30, color: RColors.sand200, margin: const EdgeInsets.only(top: 3)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
              Text(step.title,
                  style: RText.body.copyWith(
                      fontWeight: cur ? FontWeight.w700 : FontWeight.w600,
                      color: state == _S.upcoming ? RColors.sand700 : RColors.sand900)),
              if (step.optional)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    border: Border.all(color: RColors.sand300),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(Tr.t(context, 'إن كان مخططاً', 'IF PLANNED'),
                      style: RText.small.copyWith(fontSize: 10, fontWeight: FontWeight.w700, color: RColors.sand500)),
                ),
            ]),
            const SizedBox(height: 2),
            BracketText(step.desc,
                highlightBrackets: Env.showDraftContent, muted: true),
            if (cur)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(Tr.t(context, 'أنتِ هنا', 'You are here'),
                    style: RText.small.copyWith(fontWeight: FontWeight.w700, color: RColors.teal700)),
              )
            else
              InkWell(
                onTap: onHere,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(Tr.t(context, 'أنا هنا', 'I am here'),
                      style: RText.small.copyWith(fontWeight: FontWeight.w600, color: RColors.teal700)),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _circle(Color bg, Widget icon) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
        child: Center(child: icon),
      );
}

/// Row of short guides. Tap a tile to watch.
class GuideVideoRow extends StatelessWidget {
  final String group;
  const GuideVideoRow({super.key, this.group = 'surgery'});

  @override
  Widget build(BuildContext context) {
    final ar = Tr.isAr(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ar ? 'شاهدي' : 'WATCH', style: RText.eyebrow),
        const SizedBox(height: 8),
        SizedBox(
          height: 128,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final v in GuideVideos.all.where((v) => v.group == group))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: InkWell(
                    borderRadius: RRadius.mdBR,
                    onTap: () => context.push('/journey/video/${v.id}'),
                    child: Container(
                      width: 150,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: RColors.surface,
                        borderRadius: RRadius.mdBR,
                        border: Border.all(color: RColors.sand200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.play_circle_fill,
                              size: 32, color: RColors.teal700),
                          const Spacer(),
                          Text(ar ? v.titleAr : v.titleEn,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: RText.small
                                  .copyWith(fontWeight: FontWeight.w600)),
                          Text('${(v.seconds / 60).ceil()} min',
                              style: RText.small
                                  .copyWith(color: RColors.sand500)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
