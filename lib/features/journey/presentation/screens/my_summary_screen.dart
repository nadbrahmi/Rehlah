import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/journey_plans.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// Priorities she rated, most important first. "Not important" is left out.
List<MapEntry<DecisionPriority, int>> ratedPriorities(Map<String, int> levels) {
  final out = <MapEntry<DecisionPriority, int>>[];
  for (final p in JourneyPlans.priorities) {
    final l = levels[p.id];
    if (l != null && l >= 1) out.add(MapEntry(p, l));
  }
  out.sort((a, b) => b.value.compareTo(a.value));
  return out;
}

/// Plain text she can paste into a message or take to the visit.
String summaryText(Map<String, int> levels) {
  final b = StringBuffer('What matters to me, and questions for my surgeon\n');
  for (final e in ratedPriorities(levels)) {
    b.writeln('\n${e.key.title} (${JourneyPlans.levelLabel(e.value)})');
    for (final q in e.key.questions) {
      b.writeln('- $q');
    }
  }
  return b.toString().trimRight();
}

/// What matters to the patient, with questions to take to her surgeon.
/// It never says which option suits her: only her surgeon can.
class MySummaryScreen extends StatefulWidget {
  const MySummaryScreen({super.key});

  @override
  State<MySummaryScreen> createState() => _MySummaryScreenState();
}

class _MySummaryScreenState extends State<MySummaryScreen> {
  @override
  void initState() {
    super.initState();
    // Marking from initState would notify during build; wait a frame.
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => UserSession().markJourneyDone('summary'));
  }

  @override
  Widget build(BuildContext context) {
    final levels = UserSession().priorities;
    final items = ratedPriorities(levels);
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(Tr.t(context, 'ملخصي لجراحي', 'My summary for my surgeon')),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(
                Tr.t(
                  context,
                  'هذا ما يهمك أكثر، مع أسئلة تأخذينها إلى زيارتك. جراحك وحده يستطيع أن يخبرك بما يناسب جسمك وعلاجك.',
                  'Here is what matters most to you, with questions to take to your visit. Only your surgeon can tell you what suits your body and your treatment.',
                ),
                style: RText.body.copyWith(color: RColors.sand700, height: 1.45),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                JCard(
                  child: Text(
                    Tr.t(
                      context,
                      'لم تحددي أولويات بعد. ابدئي بـ «ما الذي يهمك».',
                      'You have not chosen any priorities yet. Start with "What matters to you".',
                    ),
                    style: RText.body,
                  ),
                ),
              for (final e in items) _card(context, e.key, e.value),
              const SizedBox(height: 4),
              Text(
                Tr.t(
                  context,
                  'لست متأكدة بعد؟ هذا مقبول. كثيرون يحتاجون أكثر من زيارة.',
                  'Still unsure? That is okay. Many people need more than one visit.',
                ),
                style: RText.small.copyWith(color: RColors.sand500, height: 1.5),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(children: [
            JButton(
              Tr.t(context, 'انسخي الملخص', 'Copy my summary'),
              onTap: items.isEmpty
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: summaryText(levels)));
                      if (context.mounted) {
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(
                            content: Text(Tr.t(context, 'تم نسخ الملخص', 'Summary copied')),
                          ),
                        );
                      }
                    },
            ),
            const SizedBox(height: 8),
            JButton(
              Tr.t(context, 'عدّلي أولوياتي', 'Change my priorities'),
              filled: false,
              onTap: () => context.pushReplacement('/journey/what-matters'),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _card(BuildContext context, DecisionPriority p, int level) {
    return JCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          '${Tr.t(context, 'قلتِ', 'YOU SAID')}: ${JourneyPlans.levelLabel(level).toUpperCase()}',
          style: RText.eyebrow.copyWith(color: RColors.teal700),
        ),
        const SizedBox(height: 4),
        Text(p.title, style: RText.h3),
        const SizedBox(height: 2),
        Text(p.why, style: RText.small.copyWith(color: RColors.sand500, height: 1.45)),
        const SizedBox(height: 10),
        Text(Tr.t(context, 'اسألي جراحك', 'Ask your surgeon'),
            style: RText.small.copyWith(fontWeight: FontWeight.w700)),
        for (final q in p.questions)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('•  ', style: RText.small.copyWith(color: RColors.sand500)),
              Expanded(
                child: Text(q, style: RText.small.copyWith(color: RColors.sand700, height: 1.45)),
              ),
            ]),
          ),
      ]),
    );
  }
}
