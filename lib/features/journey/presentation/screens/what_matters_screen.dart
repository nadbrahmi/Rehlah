import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/journey_plans.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// "What matters to you": a few priorities, rated by the patient. It does not
/// choose an option. The answers become questions for her surgeon.
class WhatMattersScreen extends StatefulWidget {
  const WhatMattersScreen({super.key});

  @override
  State<WhatMattersScreen> createState() => _WhatMattersScreenState();
}

class _WhatMattersScreenState extends State<WhatMattersScreen> {
  late final Map<String, int> _levels = Map.of(UserSession().priorities);

  void _save() {
    final s = UserSession();
    s.updateJourney(priorities: _levels);
    s.markJourneyDone('priorities');
    context.pushReplacement('/journey/summary');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(Tr.t(context, 'ما الذي يهمك', 'What matters to you')),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(
                Tr.t(
                  context,
                  'لا توجد إجابات صحيحة. هذا لك ولجراحك فقط للحديث عنه. لا يختار عنك.',
                  'There are no right answers. This is only for you and your surgeon to talk about. It does not choose for you.',
                ),
                style: RText.body.copyWith(color: RColors.sand700, height: 1.45),
              ),
              const SizedBox(height: 16),
              for (final p in JourneyPlans.priorities) _row(context, p),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: JButton(Tr.t(context, 'اعرض ملخصي', 'See my summary'),
              onTap: _save),
        ),
      ]),
    );
  }

  Widget _row(BuildContext context, DecisionPriority p) {
    final current = _levels[p.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.title, style: RText.body.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(children: [
          for (var level = 0; level < 3; level++) ...[
            if (level > 0) const SizedBox(width: 6),
            Expanded(child: _chip(context, p.id, level, current == level)),
          ],
        ]),
      ]),
    );
  }

  Widget _chip(BuildContext context, String id, int level, bool selected) {
    const ar = ['غير مهم', 'مهم نوعاً ما', 'مهم جداً'];
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => setState(() => _levels[id] = level),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? RColors.teal700 : RColors.sand100,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Center(
            child: Text(
              Tr.t(context, ar[level], JourneyPlans.levelLabel(level)),
              textAlign: TextAlign.center,
              style: RText.small.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : RColors.sand700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
