import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/tr.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// One question in manual onboarding. A yes moves her onto the surgery
/// journey. Anything else carries on with the usual setup.
class MastectomyCheckScreen extends StatelessWidget {
  const MastectomyCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(Tr.t(context, 'سؤال واحد', 'One quick question')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              Tr.t(context, 'هل أخبرك طبيبك أنك تحتاجين إلى استئصال الثدي؟',
                  'Has your doctor told you that you need a mastectomy?'),
              style: RText.h1.copyWith(height: 1.25),
            ),
            const SizedBox(height: 10),
            Text(
              Tr.t(
                context,
                'إذا كان الجواب نعم، سنُظهر لك رحلة خاصة بك: خياراتك، وما يهمك، وما يأتي بعد ذلك.',
                'If yes, we will show you a journey made for you: your options, what matters to you, and what comes next.',
              ),
              style: RText.body.copyWith(color: RColors.sand700, height: 1.45),
            ),
            const Spacer(),
            JButton(Tr.t(context, 'نعم', 'Yes'),
                onTap: () => context.pop(true)),
            const SizedBox(height: 10),
            JButton(Tr.t(context, 'ليس بعد أو لست متأكدة', 'Not yet, or I am not sure'),
                filled: false, onTap: () => context.pop(false)),
          ]),
        ),
      ),
    );
  }
}
