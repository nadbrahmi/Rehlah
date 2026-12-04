// Matches what a patient tells us about herself to a surgery journey.
//
// Deterministic rules only. No AI, no network. What she types is read on this
// device and never stored or sent. She always confirms the result on a
// "Does this sound right?" screen, so a wrong match is easy to correct.
//
// STATUS: DRAFT, with the rest of the journey content.

import 'journey_plans.dart';

class JourneyOption {
  final String id;
  final String en;
  final String ar;
  const JourneyOption(this.id, this.en, this.ar);
}

class JourneyMatch {
  /// False when nothing she said points to surgery. Then nothing is added.
  final bool surgery;
  final String stage; // a JourneyPlans stage id, or ''
  final String plan; // a JourneyPlans plan id, or ''

  /// Short labels shown back to her, as chips.
  final List<String> chipsEn;
  final List<String> chipsAr;

  const JourneyMatch({
    required this.surgery,
    this.stage = '',
    this.plan = '',
    this.chipsEn = const [],
    this.chipsAr = const [],
  });

  static const none = JourneyMatch(surgery: false);
}

class JourneyMatcher {
  JourneyMatcher._();

  static const options = <JourneyOption>[
    JourneyOption('surgery_maybe', 'Surgery may be part of my plan',
        'قد تكون الجراحة جزءاً من خطتي'),
    JourneyOption('mastectomy', 'I may need a mastectomy',
        'قد أحتاج إلى استئصال الثدي'),
    JourneyOption('recon_thinking', 'I am thinking about reconstruction',
        'أفكر في إعادة بناء الثدي'),
    JourneyOption('waiting', 'I am waiting for results or a plan',
        'أنتظر النتائج أو الخطة'),
    JourneyOption('had_surgery', 'I have already had surgery',
        'أجريت الجراحة بالفعل'),
    JourneyOption('none', 'None of these', 'لا شيء مما سبق'),
  ];

  static const _mastectomyWords = [
    'mastectomy', 'breast removal', 'remove my breast', 'removed my breast',
    'استئصال', 'ازالة الثدي', 'إزالة الثدي',
  ];
  static const _reconWords = [
    'reconstruct', 'rebuild', 'implant', 'diep', 'flap', 'expander',
    'اعادة بناء', 'إعادة بناء', 'اعادة البناء', 'إعادة البناء', 'حشوة',
  ];
  static const _surgeryWords = ['surgery', 'surgeon', 'operation', 'جراحة', 'عملية'];
  static const _pastWords = [
    'had my', 'had a mastectomy', 'had surgery', 'already had', 'recovering',
    'after my surgery', 'خضعت', 'أجريت', 'اجريت', 'بعد الجراحة',
  ];
  static const _noReconWords = [
    'no reconstruction', 'without reconstruction', 'stay flat', 'go flat',
    'not have reconstruction', 'not want reconstruction', 'بدون إعادة', 'بدون اعادة',
  ];
  static const _laterWords = [
    'reconstruction later', 'rebuild later', 'delayed reconstruction',
    'later reconstruction', 'لاحقا', 'لاحقاً',
  ];
  static const _implantWords = ['implant', 'expander', 'حشوة'];
  static const _diepWords = ['diep', 'flap', 'own tissue', 'my own tissue', 'نسيج'];
  static const _notDecidedWords = [
    'not sure', 'not decided', 'undecided', 'deciding', 'decide',
    'لم أقرر', 'لم اقرر', 'غير متأكدة',
  ];

  static bool _has(String t, List<String> words) =>
      words.any((w) => t.contains(w));

  /// [chosen]: ids from [options]. [text]: her own words, may be empty.
  /// [phase]: her phase from the existing onboarding page.
  static JourneyMatch match({
    required Set<String> chosen,
    required String text,
    required String phase,
  }) {
    final t = text.toLowerCase();
    final only = chosen.length == 1 && chosen.contains('none');
    if (only && t.trim().isEmpty) return JourneyMatch.none;

    final hasMastectomy = chosen.contains('mastectomy') || _has(t, _mastectomyWords);
    final thinkRecon = chosen.contains('recon_thinking') || _has(t, _reconWords);
    final surgeryMaybe = chosen.contains('surgery_maybe') || _has(t, _surgeryWords);
    final had = chosen.contains('had_surgery') ||
        _has(t, _pastWords) ||
        phase == 'Post-surgery recovery';
    final waiting = chosen.contains('waiting');

    if (!hasMastectomy && !thinkRecon && !surgeryMaybe && !had) {
      return JourneyMatch.none;
    }
    // A patient who only waits for results, with no surgery signal, gets nothing.
    if (waiting && !hasMastectomy && !thinkRecon && !had) {
      return JourneyMatch.none;
    }

    // Plan.
    var plan = 'undecided';
    if (_has(t, _noReconWords)) {
      plan = 'none';
    } else if (_has(t, _laterWords)) {
      plan = 'later';
    } else if (_has(t, _diepWords)) {
      plan = 'diep';
    } else if (_has(t, _implantWords)) {
      plan = 'implant';
    }
    if (_has(t, _notDecidedWords) && plan != 'none') plan = 'undecided';

    // Stage.
    String stage;
    if (had) {
      stage = (plan == 'later' || plan == 'undecided') && thinkRecon
          ? 'later'
          : 'recovering';
    } else if (thinkRecon || plan != 'undecided') {
      stage = 'deciding';
    } else if (hasMastectomy) {
      stage = 'new';
    } else {
      stage = JourneyPlans.stageForPhase(phase);
      if (stage.isEmpty) stage = 'new';
    }

    final en = <String>[];
    final ar = <String>[];
    void add(String e, String a) {
      en.add(e);
      ar.add(a);
    }

    if (had) {
      add('Had surgery', 'أجريت الجراحة');
    } else if (hasMastectomy) {
      add('May need a mastectomy', 'قد أحتاج إلى استئصال الثدي');
    } else {
      add('Surgery may be part of my plan', 'قد تكون الجراحة جزءاً من خطتي');
    }
    if (thinkRecon || plan != 'undecided') {
      add('Thinking about reconstruction', 'أفكر في إعادة بناء الثدي');
    }
    return JourneyMatch(
        surgery: true, stage: stage, plan: plan, chipsEn: en, chipsAr: ar);
  }
}
