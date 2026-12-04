import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// Comfort and support: validation, common feelings, a way to reach the care
/// team, and the checked community. It gives no medical advice.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  String? _feeling;

  static const _feelings = <String, String>{
    'Worried':
        'Worry is a common response when facing surgery. Writing your questions down can help you feel more prepared. Your care team can talk through any worry with you.',
    'Overwhelmed':
        'There is a lot to take in. You do not have to decide everything today. One small step at a time is enough.',
    'Unsure':
        'Feeling unsure is common, and it does not mean you are doing anything wrong. Talking it through with your surgeon or breast care nurse can help.',
    'Relieved':
        'Relief is common too. Every feeling is allowed, including good ones.',
    'Angry':
        'Anger can come with a diagnosis. It is a common response. Your care team can help you find someone to talk to.',
    'Numb':
        'Feeling numb can happen when there is too much to feel at once. It often changes with time. Tell your care team how you are.',
  };

  @override
  Widget build(BuildContext context) {
    final phone = UserSession().careTeamPhone.trim();
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(Tr.t(context, 'لستِ وحدك', 'You are not alone in this')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          JComfort(
            headline: Tr.t(context, 'أي شعور لديك اليوم مقبول.',
                'However you feel today is okay.'),
            body: Tr.t(
              context,
              'القرارات المتعلقة بجسمك قد تجلب مشاعر كثيرة معاً. كثيرون يشعرون هكذا، وغالباً ما يتغير الشعور مع الوقت.',
              'Decisions about your body can bring many feelings at once. Many people feel this way, and it often changes over time.',
            ),
          ),
          const SizedBox(height: 6),
          Text(Tr.t(context, 'مشاعر يشاركها كثيرون', 'FEELINGS MANY PEOPLE SHARE'),
              style: RText.eyebrow),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final f in _feelings.keys)
              ChoiceChip(
                label: Text(f),
                selected: _feeling == f,
                selectedColor: RColors.teal100,
                onSelected: (_) => setState(() => _feeling = _feeling == f ? null : f),
              ),
          ]),
          if (_feeling != null) ...[
            const SizedBox(height: 10),
            JCard(
              child: Text(_feelings[_feeling]!,
                  style: RText.body.copyWith(height: 1.5, color: RColors.sand700)),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            Tr.t(
              context,
              'إذا شعرتِ بأنك غير آمنة أو راودتك أفكار لإيذاء نفسك، اتصلي برقم الطوارئ المحلي أو بفريق رعايتك فوراً.',
              'If you feel unsafe or have thoughts of harming yourself, call your local emergency number or your care team right away.',
            ),
            style: RText.small.copyWith(color: RColors.sand700, height: 1.5),
          ),
          const SizedBox(height: 18),
          Text(Tr.t(context, 'فريق رعايتك', 'YOUR CARE TEAM'), style: RText.eyebrow),
          const SizedBox(height: 8),
          JCard(
            child: Row(children: [
              const Icon(Icons.phone_rounded, size: 18, color: RColors.teal700),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  phone.isEmpty
                      ? Tr.t(context, 'اطلبي رقم فريقك في زيارتك القادمة.',
                          'Ask your team for their number at your next visit.')
                      : phone,
                  style: RText.body,
                ),
              ),
              if (phone.isNotEmpty)
                IconButton(
                  tooltip: Tr.t(context, 'نسخ الرقم', 'Copy number'),
                  icon: const Icon(Icons.copy_rounded, size: 18, color: RColors.teal700),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: phone));
                    if (context.mounted) {
                      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                        SnackBar(content: Text(Tr.t(context, 'تم نسخ الرقم', 'Number copied'))),
                      );
                    }
                  },
                ),
            ]),
          ),
          const SizedBox(height: 10),
          Text(Tr.t(context, 'اسمعي من الآخرين', 'HEAR FROM OTHERS'), style: RText.eyebrow),
          const SizedBox(height: 8),
          JCard(
            color: RColors.saffron100,
            borderColor: RColors.saffron300,
            child: Text(
              Tr.t(
                context,
                'كل قصة هنا تُراجع قبل عرضها. القصص تجارب شخصية وليست نصيحة. جراحك يعرف حالتك.',
                'Every story here is checked first. Stories are personal experiences, not advice. Your surgeon knows your case.',
              ),
              style: RText.small.copyWith(color: RColors.saffron700, height: 1.5),
            ),
          ),
          JButton(Tr.t(context, 'افتحي المجتمع', 'Open the community'),
              filled: false, onTap: () => context.go('/connect')),
        ],
      ),
    );
  }
}
