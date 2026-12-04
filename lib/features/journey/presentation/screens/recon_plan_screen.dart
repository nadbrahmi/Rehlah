import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/journey_plans.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// Confirms the surgery plan the patient agreed with her surgeon.
class ReconPlanScreen extends StatefulWidget {
  const ReconPlanScreen({super.key});

  @override
  State<ReconPlanScreen> createState() => _ReconPlanScreenState();
}

class _ReconPlanScreenState extends State<ReconPlanScreen> {
  late String _selected = UserSession().reconPlan;

  void _save() {
    UserSession().updateJourney(plan: _selected);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(Tr.t(context, 'خطة جراحتك', 'Your surgery plan')),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(
                Tr.t(
                  context,
                  'رحلتك تتبع الخطة التي اتفقتِ عليها مع جراحك. يمكنك تغييرها في أي وقت.',
                  'Your journey follows the plan you and your surgeon agreed. You can change this at any time.',
                ),
                style: RText.body.copyWith(color: RColors.sand700, height: 1.45),
              ),
              const SizedBox(height: 14),
              Text(Tr.t(context, 'استئصال الثدي، مع', 'MASTECTOMY, WITH'),
                  style: RText.eyebrow),
              const SizedBox(height: 8),
              for (final p in JourneyPlans.plans) _option(context, p),
              const SizedBox(height: 4),
              Text(
                Tr.t(context, 'لست متأكدة؟ اسألي فريق رعايتك.',
                    'Not sure which applies? Ask your care team.'),
                style: RText.small.copyWith(color: RColors.sand500),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: JButton(Tr.t(context, 'اعرض رحلتي', 'Show my journey'),
              onTap: _selected.isEmpty ? null : _save),
        ),
      ]),
    );
  }

  Widget _option(BuildContext context, ReconPlan p) {
    final sel = p.id == _selected;
    return Semantics(
      selected: sel,
      button: true,
      child: JCard(
        onTap: () => setState(() => _selected = p.id),
        color: sel ? RColors.teal50 : RColors.surface,
        borderColor: sel ? RColors.teal700 : RColors.sand200,
        margin: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Icon(sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: sel ? RColors.teal700 : RColors.sand500),
          const SizedBox(width: 12),
          Expanded(
            child: Text(Tr.t(context, p.shortAr, p.short),
                style: RText.body.copyWith(fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}
