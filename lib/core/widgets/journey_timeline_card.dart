import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/rehlah_theme.dart';
import '../config/env.dart';
import '../content/journey_stages.dart';
import '../content/surgery_guide_content.dart';
import '../content/what_to_expect_content.dart' show ContentStatus;
import '../utils/tr.dart';
import '../utils/user_session.dart';

/// One timeline from diagnosis to life after treatment, with the tools that
/// belong to the patient's current stage. Shows nothing when the stage is not
/// known. Tools appear only when they have something real to show.
class JourneyTimelineCard extends StatelessWidget {
  const JourneyTimelineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    final current = JourneyStages.indexOf(session.treatmentPhase);
    if (current < 0) return const SizedBox.shrink();

    final tools = _tools(context, session, current);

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
          Text(
            Tr.t(context, 'رحلتك', 'YOUR JOURNEY'),
            style: RText.eyebrow,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < JourneyStages.all.length; i++)
            _stageRow(context, i, current),
          const SizedBox(height: 6),
          Text(
            Tr.t(
              context,
              'هذا هو المسار المعتاد. خطتك قد تكون مختلفة. اسأل فريقك.',
              'This is the usual path. Your plan may be different. Ask your team.',
            ),
            style: RText.small.copyWith(color: RColors.sand500),
          ),
          if (tools.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              Tr.t(context, 'أدوات لهذه المرحلة', 'TOOLS FOR THIS STAGE'),
              style: RText.eyebrow,
            ),
            const SizedBox(height: 6),
            ...tools,
          ],
        ],
      ),
    );
  }

  Widget _stageRow(BuildContext context, int i, int current) {
    final stage = JourneyStages.all[i];
    final isCurrent = i == current;
    final isPast = i < current;
    final label = Tr.t(context, stage.labelAr, stage.labelEn);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent
                ? RColors.teal700
                : isPast
                    ? RColors.teal100
                    : RColors.sand100,
            border: Border.all(
              color: isCurrent ? RColors.teal700 : RColors.sand300,
              width: 0.8,
            ),
          ),
          child: Icon(
            isPast ? Icons.check_rounded : Icons.circle,
            size: isPast ? 14 : 6,
            color: isCurrent
                ? Colors.white
                : isPast
                    ? RColors.teal700
                    : RColors.sand300,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: RText.body.copyWith(
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
              color: isCurrent ? RColors.sand900 : RColors.sand500,
            ),
          ),
        ),
        if (isCurrent)
          Text(
            Tr.t(context, 'أنت هنا', 'You are here'),
            style: RText.small.copyWith(
              fontWeight: FontWeight.w700,
              color: RColors.teal700,
            ),
          ),
      ]),
    );
  }

  List<Widget> _tools(BuildContext context, UserSession session, int current) {
    final tools = <Widget>[];
    final isBreast = session.cancerType.toLowerCase().contains('breast');
    // Diagnosis, planning, surgery and recovery.
    final surgeryStage = current <= 2;

    final guide = SurgeryGuideContent.pack;
    final guideVisible =
        guide.status == ContentStatus.approved || Env.showDraftContent;

    if (isBreast && surgeryStage && guideVisible) {
      tools.add(_toolTile(
        context,
        icon: Icons.menu_book_rounded,
        title: Tr.t(context, 'دليل الجراحة وإعادة بناء الثدي',
            'Surgery and reconstruction guide'),
        subtitle: Tr.t(context, 'الخيارات والأسئلة لجراحك',
            'The options, and questions for your surgeon'),
        route: '/journey/surgery-guide',
      ));
    }

    if (isBreast && surgeryStage && session.hospitalName.isNotEmpty) {
      tools.add(_toolTile(
        context,
        icon: Icons.person_search_rounded,
        title: Tr.t(context, 'أخصائيو مستشفاك', 'Specialists at your hospital'),
        subtitle: Tr.t(context, 'قائمة يضعها مستشفاك',
            'A list your hospital provides'),
        route: '/journey/specialists',
      ));
    }

    // After treatment.
    if (current == 5) {
      tools.add(_toolTile(
        context,
        icon: Icons.event_available_rounded,
        title: Tr.t(context, 'فحوصاتك ومواعيد المتابعة',
            'Your check-ups and follow-up visits'),
        subtitle: Tr.t(context, 'الجدول الذي يضعه فريقك',
            'The schedule your care team sets'),
        route: '/journey/follow-up',
      ));
    }
    return tools;
  }

  Widget _toolTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String route,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: RRadius.mdBR,
        onTap: () => context.push(route),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: RColors.teal50,
            borderRadius: RRadius.mdBR,
          ),
          child: Row(children: [
            Icon(icon, color: RColors.teal700, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: RText.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: RText.small.copyWith(color: RColors.sand500),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: RColors.teal700),
          ]),
        ),
      ),
    );
  }
}
