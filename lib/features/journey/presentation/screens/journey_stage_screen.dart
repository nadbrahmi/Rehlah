import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/journey_plans.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// Onboarding for the surgery journey: "Where are you right now?"
/// The answer decides the home screen, the tools and the journey.
class JourneyStageScreen extends StatefulWidget {
  const JourneyStageScreen({super.key});

  @override
  State<JourneyStageScreen> createState() => _JourneyStageScreenState();
}

class _JourneyStageScreenState extends State<JourneyStageScreen> {
  late String _selected;
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = UserSession();
    _selected = s.journeyStage;
    // Manual setup: start from what she told us about her stage.
    if (_selected.isEmpty && s.supabasePatientId == null) {
      _selected = JourneyPlans.stageForPhase(s.treatmentPhase);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _continue() {
    final s = UserSession();
    if (s.supabasePatientId == null && _name.text.trim().isNotEmpty) {
      s.name = _name.text.trim();
    }
    // New and deciding patients start with "not decided yet"; "later" has one
    // obvious plan. Everyone else confirms their plan on the next screen.
    // A plan her hospital already set is kept.
    String? plan;
    if (s.reconPlan.isEmpty) {
      if (_selected == 'new' || _selected == 'deciding') plan = 'undecided';
      if (_selected == 'later') plan = 'later';
    }
    final needsPlan = plan == null && s.reconPlan.isEmpty;
    s.updateJourney(carePath: 'surgery', stage: _selected, plan: plan);
    context.go(needsPlan ? '/journey/plan' : '/');
  }

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    // Ask for a name only if we do not have one yet.
    final hasName = session.supabasePatientId == null && session.name == 'Nadia';
    final hospital = session.hospitalName;
    return Scaffold(
      backgroundColor: RColors.sand50,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              children: [
                Text(Tr.t(context, 'رحلتك', 'YOUR JOURNEY'), style: RText.eyebrow),
                const SizedBox(height: 6),
                Text(
                  Tr.t(context, 'أين أنتِ في رحلتك الآن؟',
                      'Where are you on your journey right now?'),
                  style: RText.h1,
                ),
                const SizedBox(height: 8),
                if (hospital.isNotEmpty) ...[
                  Text(
                    Tr.t(context, 'أعدّ لك فريقك في $hospital هذه الرحلة.',
                        'Your care team at $hospital set up this journey for you.'),
                    style: RText.body.copyWith(
                        color: RColors.teal700, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  Tr.t(
                    context,
                    'لا توجد إجابة خاطئة. سنعرض لك ما يفيدك أكثر في هذه المرحلة. يمكنك تغييرها في أي وقت.',
                    'There is no wrong answer. We will show you what helps most at this point. You can change it any time.',
                  ),
                  style: RText.body.copyWith(color: RColors.sand700, height: 1.45),
                ),
                const SizedBox(height: 16),
                if (hasName) ...[
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: Tr.t(context, 'اسمك الأول (اختياري)',
                          'Your first name (optional)'),
                      filled: true,
                      fillColor: RColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: RRadius.mdBR,
                        borderSide: const BorderSide(color: RColors.sand200),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                for (final st in JourneyPlans.stages) _option(context, st),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: JButton(
              Tr.t(context, 'متابعة', 'Continue'),
              onTap: _selected.isEmpty ? null : _continue,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _option(BuildContext context, StageOption st) {
    final sel = st.id == _selected;
    return Semantics(
      selected: sel,
      button: true,
      child: JCard(
        onTap: () => setState(() => _selected = st.id),
        color: sel ? RColors.teal50 : RColors.surface,
        borderColor: sel ? RColors.teal700 : RColors.sand200,
        margin: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(Tr.t(context, st.ar, st.en),
              style: RText.body.copyWith(fontWeight: FontWeight.w700, height: 1.35)),
          if (!Tr.isAr(context)) ...[
            const SizedBox(height: 2),
            Text(st.subEn,
                style: RText.small.copyWith(color: RColors.sand500)),
          ],
        ]),
      ),
    );
  }
}
