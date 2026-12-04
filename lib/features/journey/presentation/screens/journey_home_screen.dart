import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/journey_plans.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';
import 'journey_screen.dart';

/// Home for patients on the surgery journey. What it shows depends on the
/// stage the patient chose when she started.
class JourneyHomeScreen extends StatelessWidget {
  const JourneyHomeScreen({super.key});

  static const _hero = <String, List<String>>{
    'new': ['You are not alone. Let us take this one step at a time.', 'أنتِ لستِ وحدك. لنأخذ هذا خطوة خطوة.'],
    'deciding': ['You do not have to decide today.', 'لا يجب أن تقرري اليوم.'],
    'planned': ['Getting ready, one small step at a time.', 'نستعد، خطوة صغيرة في كل مرة.'],
    'recovering': ['Rest is part of healing.', 'الراحة جزء من التعافي.'],
    'later': ['There is no deadline for this decision.', 'لا يوجد موعد نهائي لهذا القرار.'],
    'beyond': ['Looking after yourself, one check-up at a time.', 'نعتني بكِ، فحصاً بعد فحص.'],
  };

  static const _heroSub = <String, String>{
    'new': 'Many people feel overwhelmed at first. Start with what helps you most.',
    'deciding': 'Many people find it helps to go at their own pace.',
    'planned': 'Your journey shows what usually comes next.',
    'recovering': 'Your journey shows what usually comes next.',
    'later': 'Take the time you need. Your options can be explored when you are ready.',
    'beyond': 'Your check-ups and support are here whenever you need them.',
  };

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    return Scaffold(
      backgroundColor: RColors.sand50,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: session,
          builder: (context, _) => _body(context, session),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, UserSession s) {
    final stage = _hero.containsKey(s.journeyStage) ? s.journeyStage : 'new';
    final plan = JourneyPlans.byId(s.reconPlan) ?? JourneyPlans.byId('undecided')!;
    final showDecision =
        stage == 'new' || stage == 'deciding' || stage == 'later' || plan.id == 'undecided';
    final cur = JourneyScreen.currentIndex(s, plan);
    final step = plan.steps[cur];
    final name = s.name.trim();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Row(children: [
            Expanded(
              child: Text(
                name.isEmpty
                    ? Tr.t(context, 'مرحباً', 'Hello')
                    : '${Tr.t(context, 'مرحباً', 'Hello')}, $name',
                style: RText.h1,
              ),
            ),
            IconButton(
              tooltip: Tr.t(context, 'الملف الشخصي', 'Profile'),
              icon: const Icon(Icons.person_outline_rounded, color: RColors.sand700),
              onPressed: () => context.go('/profile'),
            ),
          ]),
        ),
        JComfort(
          headline: Tr.t(context, _hero[stage]![1], _hero[stage]![0]),
          body: Tr.isAr(context) ? '' : _heroSub[stage]!,
        ),
        if (showDecision) _decisionCard(context, s),
        JCard(
          onTap: () => context.push('/journey/steps'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Tr.t(context, 'رحلتك', 'YOUR JOURNEY'), style: RText.eyebrow),
            const SizedBox(height: 4),
            Text(plan.title, style: RText.small.copyWith(color: RColors.sand500)),
            const SizedBox(height: 8),
            Text(step.title, style: RText.h3),
            const SizedBox(height: 2),
            Text(Tr.t(context, 'أنتِ هنا', 'You are here'),
                style: RText.small.copyWith(fontWeight: FontWeight.w700, color: RColors.teal700)),
            const SizedBox(height: 8),
            Text(Tr.t(context, 'شاهدي كل الخطوات', 'See all steps'),
                style: RText.small.copyWith(fontWeight: FontWeight.w600, color: RColors.teal700)),
          ]),
        ),
        ..._tools(context, s, stage),
      ],
    );
  }

  Widget _decisionCard(BuildContext context, UserSession s) {
    final items = <_DecisionItem>[
      _DecisionItem('learn', 'تعرّفي على الخيارات', 'Learn about the options',
          'Implant, your own tissue, later, or none', '/journey/surgery-guide'),
      _DecisionItem('priorities', 'ما الذي يهمك', 'What matters to you',
          'A few questions about your priorities', '/journey/what-matters'),
      _DecisionItem('summary', 'أسئلة لجراحك', 'Questions for your surgeon',
          'Made from your answers', '/journey/summary'),
      _DecisionItem('specialists', 'تعرّفي على الأخصائيين', 'Meet the specialists',
          'From your hospital\'s list', '/journey/specialists'),
    ];
    final firstOpen = items.indexWhere((i) => !s.journeyDone.contains(i.id));
    return JCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(Tr.t(context, 'قرارك', 'YOUR DECISION'), style: RText.eyebrow),
        const SizedBox(height: 6),
        for (var i = 0; i < items.length; i++)
          _decisionRow(context, s, items[i], i + 1, i == firstOpen),
      ]),
    );
  }

  Widget _decisionRow(BuildContext context, UserSession s, _DecisionItem it, int n, bool current) {
    final done = s.journeyDone.contains(it.id);
    return InkWell(
      onTap: () {
        // Opening a step counts as visiting it; the guide and specialists are
        // plain reading, so there is nothing more to complete.
        if (it.id == 'learn' || it.id == 'specialists') s.markJourneyDone(it.id);
        context.push(it.route);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done || current ? RColors.teal700 : RColors.sand100,
            ),
            child: Center(
              child: done
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : Text('$n',
                      style: RText.small.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: current ? Colors.white : RColors.sand500)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Tr.t(context, it.ar, it.en),
                  style: RText.body.copyWith(fontWeight: current ? FontWeight.w700 : FontWeight.w600)),
              if (!Tr.isAr(context))
                Text(it.sub, style: RText.small.copyWith(color: RColors.sand500)),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: RColors.sand500),
        ]),
      ),
    );
  }

  List<Widget> _tools(BuildContext context, UserSession s, String stage) {
    final support = JTile(
      title: Tr.t(context, 'دعم وطمأنينة', 'Support and comfort'),
      subtitle: Tr.t(context, 'مشاعرك، فريق رعايتك، وقصص من الآخرين',
          'Your feelings, your care team, and stories from others'),
      onTap: () => context.push('/journey/support'),
    );
    final followUp = JTile(
      title: Tr.t(context, 'فحوصاتك ومواعيد المتابعة', 'Your check-ups'),
      subtitle: Tr.t(context, 'زيارات وفحوصات حدّدها فريقك',
          'Visits and scans your team has set'),
      onTap: () => context.push('/journey/follow-up'),
    );
    final specialists = s.hospitalName.isEmpty
        ? null
        : JTile(
            title: Tr.t(context, 'أخصائيو مستشفاك', 'Specialists at your hospital'),
            subtitle: Tr.t(context, 'قائمة يضعها مستشفاك. ليست ترتيباً.',
                'Listed by your hospital. Not a ranking.'),
            onTap: () {
              s.markJourneyDone('specialists');
              context.push('/journey/specialists');
            },
          );
    switch (stage) {
      case 'planned':
        return [if (specialists != null) specialists, support];
      case 'recovering':
      case 'beyond':
        return [followUp, support];
      default:
        return [support];
    }
  }
}

class _DecisionItem {
  final String id;
  final String ar;
  final String en;
  final String sub;
  final String route;
  const _DecisionItem(this.id, this.ar, this.en, this.sub, this.route);
}
