import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/content/journey_matcher.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../core/widgets/journey_widgets.dart';
import '../../../../theme/rehlah_theme.dart';

/// Extra onboarding page: "Tell us a little more". Options, or her own words.
/// Opened from the existing onboarding after the phase page, and again from
/// "Change my situation" in her journey. What she types stays on this device.
class TellMoreScreen extends StatefulWidget {
  const TellMoreScreen({super.key});

  @override
  State<TellMoreScreen> createState() => _TellMoreScreenState();
}

class _TellMoreScreenState extends State<TellMoreScreen> {
  final Set<String> _chosen = {};
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    setState(() {
      if (id == 'none') {
        _chosen
          ..clear()
          ..add('none');
      } else {
        _chosen.remove('none');
        if (!_chosen.add(id)) _chosen.remove(id);
      }
    });
  }

  Future<void> _continue() async {
    final match = JourneyMatcher.match(
      chosen: _chosen,
      text: _text.text,
      phase: UserSession().treatmentPhase,
    );
    if (!match.surgery) {
      // Nothing points to surgery: add nothing, carry on with the app.
      UserSession().updateJourney(carePath: '');
      if (mounted) context.pop(false);
      return;
    }
    final ok = await context.push<bool>('/journey/confirm', extra: match);
    if (!mounted) return;
    if (ok == true) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final can = _chosen.isNotEmpty || _text.text.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(''),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(Tr.t(context, 'أخبرينا قليلاً أكثر.', 'Tell us a little more.'),
                  style: RText.h1),
              const SizedBox(height: 6),
              Text(
                Tr.t(
                    context,
                    'اختاري كل ما ينطبق، أو اكتبي بكلماتك. يساعدنا ذلك على عرض ما يفيدك الآن.',
                    'Choose all that fit, or write it in your own words. It helps us show what is useful now.'),
                style: RText.body.copyWith(color: RColors.sand700, height: 1.45),
              ),
              const SizedBox(height: 16),
              for (final o in JourneyMatcher.options)
                _optionRow(context, o),
              const SizedBox(height: 14),
              Text(Tr.t(context, 'أو بكلماتك', 'OR IN YOUR OWN WORDS'),
                  style: RText.eyebrow),
              const SizedBox(height: 8),
              TextField(
                controller: _text,
                minLines: 2,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: RColors.surface,
                  hintText: Tr.t(context, 'مثال: قال طبيبي إنني قد أحتاج استئصال الثدي',
                      'For example: my doctor mentioned a mastectomy'),
                  border: OutlineInputBorder(
                    borderRadius: RRadius.mdBR,
                    borderSide: const BorderSide(color: RColors.sand200),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                Tr.t(context, 'ما تكتبينه يبقى على هاتفك.',
                    'What you write stays on your phone.'),
                style: RText.small.copyWith(color: RColors.sand500),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: JButton(Tr.t(context, 'متابعة', 'Continue'),
              onTap: can ? _continue : null),
        ),
      ]),
    );
  }

  Widget _optionRow(BuildContext context, JourneyOption o) {
    final on = _chosen.contains(o.id);
    return JCard(
      onTap: () => _toggle(o.id),
      color: on ? RColors.teal50 : RColors.surface,
      borderColor: on ? RColors.teal700 : RColors.sand200,
      child: Row(children: [
        Icon(on ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: on ? RColors.teal700 : RColors.sand300),
        const SizedBox(width: 12),
        Expanded(
          child: Text(Tr.t(context, o.ar, o.en),
              style: RText.body.copyWith(fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

/// "Here is what we understood." She confirms or goes back to change it.
class ConfirmJourneyScreen extends StatelessWidget {
  final JourneyMatch match;
  const ConfirmJourneyScreen({super.key, required this.match});

  void _yes(BuildContext context) {
    final s = UserSession();
    s.updateJourney(carePath: 'surgery', stage: match.stage, plan: match.plan);
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final chips = Tr.isAr(context) ? match.chipsAr : match.chipsEn;
    final phase = UserSession().treatmentPhase;
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: journeyAppBar(''),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(Tr.t(context, 'هذا ما فهمناه.', 'Here is what we understood.'),
                  style: RText.h1),
              const SizedBox(height: 6),
              Text(Tr.t(context, 'هل هذا صحيح؟ يمكنك تغيير أي شيء.',
                      'Is this right? You can change anything.'),
                  style: RText.body.copyWith(color: RColors.sand700)),
              const SizedBox(height: 16),
              JCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(Tr.t(context, 'وضعك', 'YOUR SITUATION'), style: RText.eyebrow),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _chip(phase),
                    for (final c in chips) _chip(c),
                  ]),
                ]),
              ),
              const SizedBox(height: 8),
              Text(Tr.t(context, 'سيضيف رحلة إلى تطبيقك', 'REHLAH WILL ADD TO YOUR APP'),
                  style: RText.eyebrow),
              const SizedBox(height: 8),
              JCard(
                child: Column(children: [
                  _added(context, 'خطوة تالية في الرئيسية', 'A next step on Home',
                      'خطوة صغيرة في كل مرة', 'One small step at a time'),
                  _added(context, 'خطتك في صحتي', 'Your plan in My Health',
                      'الخطوات بالترتيب', 'The steps, in order'),
                  _added(context, 'دعم في التواصل', 'Support in Connect',
                      'راحة وأشخاص مروا بذلك', 'Comfort and others who have been there'),
                ]),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(children: [
            JButton(Tr.t(context, 'نعم، هذا أنا', 'Yes, that is me'),
                onTap: () => _yes(context)),
            const SizedBox(height: 10),
            JButton(Tr.t(context, 'ليس تماماً، سأغيّر', 'Not quite, let me change it'),
                filled: false, onTap: () => context.pop(false)),
          ]),
        ),
      ]),
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: RColors.teal50,
          border: Border.all(color: RColors.teal700),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(t,
            style: RText.small.copyWith(
                fontWeight: FontWeight.w600, color: RColors.teal700)),
      );

  Widget _added(BuildContext c, String ar, String en, String subAr, String subEn) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.check_rounded, size: 18, color: RColors.teal700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Tr.t(c, ar, en),
                  style: RText.body.copyWith(fontWeight: FontWeight.w700)),
              Text(Tr.t(c, subAr, subEn),
                  style: RText.small.copyWith(color: RColors.sand500)),
            ]),
          ),
        ]),
      );
}
