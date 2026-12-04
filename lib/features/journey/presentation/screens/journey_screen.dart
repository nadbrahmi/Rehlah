import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/env.dart';
import '../../../../core/content/journey_plans.dart';
import '../../../../core/content/what_to_expect_content.dart' show ContentStatus;
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/bracket_text.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// The patient's personal journey: the steps of her own surgery plan, with
/// "You are here".
class JourneyScreen extends StatelessWidget {
  /// False when shown as a tab inside the app shell.
  final bool showBack;
  const JourneyScreen({super.key, this.showBack = true});

  /// Index of the current step for the patient's plan.
  static int currentIndex(UserSession s, ReconPlan plan) {
    if (s.journeyStep >= 0) return s.journeyStep.clamp(0, plan.steps.length - 1);
    return JourneyPlans.startIndex(plan.id, s.journeyStage);
  }

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: showBack
          ? journeyAppBar(Tr.t(context, 'رحلتك', 'Your journey'))
          : null,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: session,
          builder: (context, _) {
            final plan = JourneyPlans.byId(session.reconPlan);
            if (plan == null) return _noPlan(context);
            final cur = currentIndex(session, plan);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                Text(Tr.t(context, 'رحلتك', 'YOUR JOURNEY'), style: RText.eyebrow),
                const SizedBox(height: 4),
                Text(plan.title, style: RText.h2.copyWith(height: 1.3)),
                const SizedBox(height: 8),
                Row(children: [
                  if (JourneyContent.status == ContentStatus.draft) ...[
                    const DraftChip(),
                    const SizedBox(width: 10),
                  ],
                  InkWell(
                    onTap: () => context.push('/journey/plan'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        Tr.t(context, 'غيّري خطتي', 'Change my plan'),
                        style: RText.small.copyWith(
                            fontWeight: FontWeight.w700, color: RColors.teal700),
                      ),
                    ),
                  ),
                ]),
                _dateRow(context, session),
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
                ..._tools(context, plan),
                const SizedBox(height: 4),
                Text(
                  Tr.t(
                    context,
                    'هذا هو المسار المعتاد لخطتك. خطة جراحك تأتي أولاً. إذا أوصى فريقك بعلاج إضافي، ستتغير رحلتك.',
                    'This is the usual path for this plan. Your surgeon\'s plan comes first. If your team recommends more treatment, your journey will change.',
                  ),
                  style: RText.small.copyWith(color: RColors.sand500, height: 1.5),
                ),
              ],
            );
          },
        ),
      ),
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
            style: RText.small.copyWith(fontWeight: FontWeight.w600, color: RColors.teal700),
          ),
        ]),
      ),
    );
  }

  Widget _noPlan(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            Tr.t(context, 'اختاري خطة جراحتك لترى رحلتك.',
                'Choose your surgery plan to see your journey.'),
            style: RText.body,
          ),
          const SizedBox(height: 14),
          JButton(Tr.t(context, 'اختاري خطتي', 'Choose my plan'),
              onTap: () => context.push('/journey/plan')),
        ]),
      );

  List<Widget> _tools(BuildContext context, ReconPlan plan) {
    final s = UserSession();
    final guide = JTile(
      title: Tr.t(context, 'دليل الجراحة وإعادة البناء', 'Surgery and reconstruction guide'),
      subtitle: Tr.t(context, 'الخيارات والتوقيت وأسئلة لجراحك',
          'Options, timing and questions to ask'),
      draft: true,
      onTap: () {
        s.markJourneyDone('learn');
        context.push('/journey/surgery-guide');
      },
    );
    final specialists = s.hospitalName.isEmpty
        ? const SizedBox.shrink()
        : JTile(
            title: Tr.t(context, 'أخصائيو مستشفاك', 'Specialists at your hospital'),
            subtitle: Tr.t(context, 'قائمة يضعها مستشفاك. ليست ترتيباً.',
                'Listed by your hospital. Not a ranking.'),
            onTap: () {
              s.markJourneyDone('specialists');
              context.push('/journey/specialists');
            },
          );
    final followUp = JTile(
      title: Tr.t(context, 'فحوصاتك ومواعيد المتابعة', 'Your check-ups'),
      subtitle: Tr.t(context, 'زيارات وفحوصات حدّدها فريقك',
          'Visits and scans your team has set'),
      onTap: () => context.push('/journey/follow-up'),
    );
    switch (plan.id) {
      case 'undecided':
      case 'later':
        return [guide, specialists];
      case 'none':
        return [followUp];
      default:
        return [specialists, followUp];
    }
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
