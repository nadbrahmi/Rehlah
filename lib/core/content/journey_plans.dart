// Personal journey content for mastectomy and reconstruction (surgery only).
//
// STATUS: DRAFT. Neutral patient education. It describes the usual path and
// never says which option to choose. A breast or plastic surgeon must review
// it before any patient sees it. Text in [square brackets] is hospital or
// surgeon specific and must be confirmed. Arabic labels need a native review.
//
// Rules for editing this file:
//   * Timings and medical instructions come from public patient information
//     (HAS/INCa, Ligue contre le cancer, Deutsche Krebsgesellschaft, Macmillan,
//     Cancer Research UK, BAPRAS, HUG) and each ends with a [Surgeon: ...] check.
//   * The surgeon or hospital always has the last word on any figure.
//   * No ranking, no "best", no "should", no "normal".
//   * Decision priorities become questions for the surgeon, never a result.

import '../config/env.dart';
import 'what_to_expect_content.dart' show ContentStatus;

class JourneyContent {
  JourneyContent._();

  static const ContentStatus status = ContentStatus.draft;

  /// Draft content is shown only in advisor review builds.
  static bool get visible =>
      status == ContentStatus.approved || Env.showDraftContent;
}

class StageOption {
  final String id;
  final String en;
  final String ar;
  final String subEn;
  const StageOption(this.id, this.en, this.ar, this.subEn);
}

class JourneyStep {
  final String title;
  final String desc;
  final bool optional;
  const JourneyStep(this.title, this.desc, {this.optional = false});
}

class ReconPlan {
  final String id;
  final String short; // shown in the plan picker
  final String shortAr;
  final String title; // shown on the journey
  final List<JourneyStep> steps;
  const ReconPlan(this.id, this.short, this.shortAr, this.title, this.steps);
}

class DecisionPriority {
  final String id;
  final String title;
  final String why;
  final List<String> questions;
  const DecisionPriority(this.id, this.title, this.why, this.questions);
}

class JourneyPlans {
  JourneyPlans._();

  static const List<StageOption> stages = [
    StageOption('new', 'I have just been told I need a mastectomy',
        'تم إخباري للتو أنني أحتاج إلى استئصال الثدي', 'I want to understand what is ahead'),
    StageOption('deciding', 'I am deciding about reconstruction',
        'أنا أقرر بشأن إعادة بناء الثدي', 'I want to understand my choices'),
    StageOption('planned', 'I have decided and my surgery is planned',
        'اتخذت قراري وجراحتي مخططة', 'I want to be ready'),
    StageOption('recovering', 'I have had my mastectomy',
        'أجريت عملية استئصال الثدي', 'I am recovering'),
    StageOption('later', 'I am thinking about reconstruction later',
        'أفكر في إعادة البناء لاحقاً', 'My mastectomy was some time ago'),
    StageOption('beyond', 'My treatment is behind me',
        'علاجي أصبح خلفي', 'I want to stay well and keep up my check-ups'),
  ];

  static const _plan = JourneyStep('Your surgical plan',
      'You and your surgeon agree the operation.');
  static const _ready = JourneyStep('Getting ready',
      'Tests and visits before surgery. [Hospital: what to bring and when to arrive]');
  static const _check = JourneyStep('Check-up with your surgeon',
      'A clinic check a few weeks after surgery to see that wounds are healing, and a review some months later. Your team also talks through your lab results. [Surgeon: your dates]');
  static const _long = JourneyStep('Long-term check-ups',
      'Visits and scans on the schedule your team sets. Many guidelines have clinic visits about every 3 months in the first years, then less often, with yearly breast imaging where it applies. [Hospital: your schedule]');
  static const _hospital = JourneyStep('In hospital',
      'Drain and wound care are shown to you. After an implant, up to about 2 nights is typical. After a flap, up to about a week. [Surgeon: your stay]');

  static const List<ReconPlan> plans = [
    ReconPlan(
      'implant',
      'Implant reconstruction at the same time',
      'إعادة البناء بالحشوة في نفس الوقت',
      'Mastectomy with implant reconstruction at the same time',
      [
        _plan,
        _ready,
        JourneyStep('Surgery day',
            'Mastectomy, with an implant or tissue expander placed in the same operation.'),
        _hospital,
        JourneyStep('Recovering at home',
            'Rest and wound care as your team shows you. A soft bra without underwires is often advised at first. Sports that load the chest usually wait at least a month. [Surgeon: when to restart usual activity]'),
        _check,
        JourneyStep('Expander filling and exchange',
            'If an expander was used: filling visits in clinic, then a second operation for the implant, often 3 to 6 months after the first. [Surgeon: timing]',
            optional: true),
        _long,
      ],
    ),
    ReconPlan(
      'diep',
      'DIEP flap (own tissue) at the same time',
      'إعادة البناء بنسيج الجسم (DIEP) في نفس الوقت',
      'Mastectomy with DIEP flap reconstruction at the same time',
      [
        _plan,
        _ready,
        JourneyStep('Surgery day',
            'Mastectomy and DIEP flap in one long operation, often 5 to 10 hours, with two surgical sites.'),
        JourneyStep('In hospital',
            'Your team checks the new breast often in the first days. A stay of up to about a week is typical. [Surgeon: your stay and checks]'),
        JourneyStep('Recovering at home',
            'Chest and abdomen both heal. Recovery is often around 7 weeks, and a return to sport is often 8 to 10 weeks or more. The tummy can take 6 months or more to feel supple. A compression garment is worn for some weeks. [Surgeon: recovery time and lifting limits]'),
        _check,
        JourneyStep('Revision or nipple reconstruction',
            'Small follow-up operations some people choose, such as a nipple from your own tissue a few months later, often as day surgery. A tattoo can follow a few weeks after. [Surgeon: timing]',
            optional: true),
        _long,
      ],
    ),
    ReconPlan(
      'later',
      'Reconstruction later, after healing',
      'إعادة البناء لاحقاً بعد التعافي',
      'Mastectomy now, reconstruction later',
      [
        _plan,
        _ready,
        JourneyStep('Surgery day',
            'Mastectomy only. Reconstruction is planned for a later date.'),
        JourneyStep('Recovering at home',
            'Rest and wound care as your team shows you.'),
        _check,
        JourneyStep('Deciding about reconstruction',
            'There is no rush. Read the guide and meet a reconstruction surgeon. [Surgeon: timing]'),
        JourneyStep('Reconstruction surgery',
            'A separate operation, with its own hospital stay and recovery, usually planned a few months after treatment ends. [Surgeon: timing]'),
        _long,
      ],
    ),
    ReconPlan(
      'none',
      'No reconstruction',
      'بدون إعادة بناء',
      'Mastectomy without reconstruction',
      [
        _plan,
        _ready,
        JourneyStep('Surgery day', 'Mastectomy. The chest can be closed flat.'),
        _hospital,
        JourneyStep('Recovering at home',
            'Rest and wound care as your team shows you.'),
        _check,
        JourneyStep('External breast form',
            'If you wish: a fitting with a breast care nurse. [Hospital: where to be fitted]',
            optional: true),
        _long,
      ],
    ),
    ReconPlan(
      'undecided',
      'I have not decided yet',
      'لم أقرر بعد',
      'Mastectomy, reconstruction plan not decided yet',
      [
        _plan,
        JourneyStep('Decide about reconstruction',
            'Implant, your own tissue, later, or none. You do not have to decide everything today.'),
        JourneyStep('Getting ready',
            'Your steps will be filled in once you choose.'),
        JourneyStep('Surgery and recovery',
            'Your steps will be filled in once you choose.'),
        JourneyStep('Check-ups',
            'Your steps will be filled in once you choose.'),
      ],
    ),
  ];

  /// Manual onboarding adds the "Tell us a little more" page only for breast
  /// cancer patients at these early stages.
  static bool offerJourney(String cancerType, String phase) =>
      cancerType == 'Breast' &&
      (phase == 'Just diagnosed' ||
          phase == 'Awaiting treatment plan' ||
          phase == 'Post-surgery recovery');

  /// The stage that matches what she said in manual onboarding.
  static String stageForPhase(String phase) {
    switch (phase) {
      case 'Just diagnosed':
        return 'new';
      case 'Awaiting treatment plan':
        return 'deciding';
      case 'Post-surgery recovery':
        return 'recovering';
      default:
        return '';
    }
  }

  static ReconPlan? byId(String id) {
    for (final p in plans) {
      if (p.id == id) return p;
    }
    return null;
  }

  static StageOption? stageById(String id) {
    for (final s in stages) {
      if (s.id == id) return s;
    }
    return null;
  }

  // Where "You are here" starts, from the stage the patient chose.
  static const Map<String, Map<String, int>> _start = {
    'implant': {'new': 0, 'deciding': 0, 'planned': 1, 'recovering': 4, 'later': 5, 'beyond': 7},
    'diep': {'new': 0, 'deciding': 0, 'planned': 1, 'recovering': 4, 'later': 5, 'beyond': 7},
    'none': {'new': 0, 'deciding': 0, 'planned': 1, 'recovering': 4, 'later': 5, 'beyond': 7},
    'later': {'new': 0, 'deciding': 0, 'planned': 1, 'recovering': 3, 'later': 5, 'beyond': 7},
    'undecided': {'new': 0, 'deciding': 1, 'planned': 2, 'recovering': 3, 'later': 1, 'beyond': 4},
  };

  static int startIndex(String planId, String stageId) {
    final plan = byId(planId);
    if (plan == null) return 0;
    final i = _start[planId]?[stageId] ?? 0;
    return i.clamp(0, plan.steps.length - 1);
  }

  static const List<DecisionPriority> priorities = [
    DecisionPriority(
      'shorter_recovery',
      'A shorter recovery',
      'Recovery differs between operations and between people.',
      [
        'What is the usual recovery for each option that may suit me?',
        'When could I return to my usual activities?',
      ],
    ),
    DecisionPriority(
      'other_site',
      'Avoiding another surgical site on my body',
      'Some options use tissue from another part of the body.',
      [
        'Which options would need a second surgical site?',
        'What would healing at that site involve?',
      ],
    ),
    DecisionPriority(
      'no_implant',
      'Avoiding an implant in my body',
      'Some options use an implant and some do not.',
      [
        'Which options would not use an implant?',
        'What are the long-term differences between them?',
      ],
    ),
    DecisionPriority(
      'fewer_ops',
      'Having fewer operations overall',
      'Some options happen in stages.',
      [
        'How many operations would each option usually involve?',
        'What could add another operation later?',
      ],
    ),
    DecisionPriority(
      'back_to_activity',
      'Getting back to my usual activities soon',
      'Activity limits differ between options.',
      [
        'What activity limits would I have, and for how long?',
        'What would my first weeks at home look like?',
      ],
    ),
    DecisionPriority(
      'decide_later',
      'Keeping the option to decide later',
      'Timing can be a choice.',
      [
        'Can I decide later, and how would that change my options?',
      ],
    ),
  ];

  /// Priority levels: 0 not important, 1 somewhat, 2 very important.
  static String levelLabel(int level) =>
      const ['Not important', 'Somewhat important', 'Very important'][level.clamp(0, 2)];
}
