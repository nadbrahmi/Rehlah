// ─────────────────────────────────────────────────────────────────────────────
// What to expect today: structured patient content per regimen.
//
// STATUS: every pack below is DRAFT. Nothing here is clinical advice until a
// named oncologist signs it off. Text in [square brackets] is hospital-specific
// and must be confirmed by the advisor or the hospital before use.
//
// A pack is only shown to patients when its status is `approved`, or when the
// app runs with SHOW_DRAFT_CONTENT=true (advisor review builds). Approved packs
// must not contain [brackets] (checked by test/what_to_expect_content_test.dart).
//
// Wording rules: say "common", never "normal"; no AI text; the app never tells
// a patient a symptom is safe. See claude/Rehlah_Content_Pack_Structure.md.
// ─────────────────────────────────────────────────────────────────────────────

import '../utils/protocols.dart';

enum ContentStatus { draft, approved }

class ExpectCard {
  final String title;
  final String dayLabel;
  final int dayStart;
  final int dayEnd;
  final List<String> commonNow;
  final List<String> whatHelps;
  final List<String> callIf;

  const ExpectCard({
    required this.title,
    required this.dayLabel,
    required this.dayStart,
    required this.dayEnd,
    required this.commonNow,
    required this.whatHelps,
    required this.callIf,
  });

  bool covers(int day) => day >= dayStart && day <= dayEnd;
}

class ExpectPack {
  final String id;
  final String regimen;
  final String version;
  final ContentStatus status;
  final int cycleLength;
  final List<ExpectCard> cards;

  /// Short extra line per cycle number (1-based). Optional.
  final Map<int, String> cycleNotes;

  const ExpectPack({
    required this.id,
    required this.regimen,
    required this.version,
    required this.status,
    required this.cycleLength,
    required this.cards,
    this.cycleNotes = const {},
  });

  ExpectCard? cardForDay(int day) {
    for (final c in cards) {
      if (c.covers(day)) return c;
    }
    return null;
  }

  String? noteForCycle(int cycle) => cycleNotes[cycle];
}

class WhatToExpectContent {
  WhatToExpectContent._();

  static const List<ExpectPack> packs = [acPack, tcPack, cmfPack];

  /// The pack for a patient's regimen, or null when there is no content yet
  /// (for example the Taxol block of AC-T).
  static ExpectPack? packFor(BreastProtocol protocol,
      {bool isTaxolPhase = false}) {
    switch (protocol) {
      case BreastProtocol.act:
        return isTaxolPhase ? null : acPack;
      case BreastProtocol.tc:
        return tcPack;
      case BreastProtocol.cmf:
        return cmfPack;
    }
  }

  // ── Shared text ────────────────────────────────────────────────────────────

  static const String _fever =
      'Temperature of [38.0°C / 100.4°F: advisor to confirm] or higher, or chills or shaking';

  static const String _bloodTest =
      'Before the next cycle you will have a blood test to check your counts are high enough to continue. If they are not, your doctor may wait a few days. That is the doctor\'s decision and not a sign that treatment is failing. [Advisor to approve this sentence]';

  // ── AC (doxorubicin + cyclophosphamide), 21-day cycle ──────────────────────

  static const ExpectPack acPack = ExpectPack(
    id: 'ac-breast',
    regimen: 'AC',
    version: '0.1',
    status: ContentStatus.draft,
    cycleLength: 21,
    cycleNotes: {
      1: 'This first cycle shows how your body reacts. Your team will use it to plan the next ones.',
      2: 'Hair loss is usually well under way. A head covering and gentle scalp care can help.',
      3: 'It is common to feel more tired each cycle.',
      4: 'This is the last AC cycle. Your care plan shows what comes next. [Advisor to confirm]',
    },
    cards: [
      ExpectCard(
        title: 'Treatment day',
        dayLabel: 'Day 1',
        dayStart: 1,
        dayEnd: 1,
        commonNow: [
          'Both drugs go into a vein. The drip is short (about 15 minutes for doxorubicin and 30 for cyclophosphamide), but the visit is longer with checks and waiting. [Hospital: typical time on site]',
        ],
        whatHelps: [
          'Drink plenty of fluids from the day before for 2 to 3 days. This protects the bladder. [Advisor: confirm amount]',
          'Bring a snack, something to read, and someone to go home with.',
          'Your urine may look red or pink for a day or two. This is the drug colour and is common. [Advisor to confirm wording]',
        ],
        callIf: [
          'Pain when passing urine',
          'Blood in your urine',
          'Passing only small amounts often',
        ],
      ),
      ExpectCard(
        title: 'Anti-sickness days',
        dayLabel: 'Days 2 to 4',
        dayStart: 2,
        dayEnd: 4,
        commonNow: [
          'Nausea and tiredness are common. If you were given a steroid for sickness, you may sleep badly and feel wired, and an upset stomach is possible. [Hospital pre-medication plan]',
        ],
        whatHelps: [
          'Take anti-sickness tablets at the times you were told. Do not wait until you feel sick.',
          'Small meals and regular sips of fluid.',
          'Rest when you need to.',
        ],
        callIf: [
          'You cannot keep fluids down',
          'You feel dizzy or faint',
        ],
      ),
      ExpectCard(
        title: 'Counts start to fall',
        dayLabel: 'Days 5 to 6',
        dayStart: 5,
        dayEnd: 6,
        commonNow: [
          'Energy dips. Your white blood cells are starting to fall, so infections are easier to catch from here.',
        ],
        whatHelps: [
          'Wash hands often.',
          'Stay away from people who are unwell.',
          'Brush teeth gently.',
        ],
        callIf: [
          _fever,
        ],
      ),
      ExpectCard(
        title: 'Lowest point of your blood counts',
        dayLabel: 'Days 7 to 14',
        dayStart: 7,
        dayEnd: 14,
        commonNow: [
          'This is when blood counts are usually at their lowest. Published AC information puts the low point around days 7 to 12, and doxorubicin up to day 14. Infection risk is highest in this window. Tiredness, mouth soreness and loose or hard stools are common. [Advisor: confirm window]',
        ],
        whatHelps: [
          'Take your temperature each day and any time you feel hot, shivery or unwell. [Advisor: how often]',
          'Avoid crowds and people with colds.',
          'Rinse your mouth gently with [hospital mouthwash]. Use a soft toothbrush.',
        ],
        callIf: [
          _fever,
          'Sore throat, new cough, or other signs of infection',
          'Mouth sores that make eating or drinking hard',
          'Unusual bruising, tiny red spots on arms or legs, or bleeding that will not stop',
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Recovery',
        dayLabel: 'Days 15 to 21',
        dayStart: 15,
        dayEnd: 21,
        commonNow: [
          'Counts usually start to recover and are often back by about day 17 to 21. Energy slowly returns.',
          'Hair: in cycle 1, hair loss often starts about 2 to 3 weeks after the first treatment. Your scalp may feel tender. [Hospital: scalp cooling available?]',
          _bloodTest,
        ],
        whatHelps: [
          'Ask for a wig or head covering before hair loss starts.',
          'Use a gentle shampoo and a soft brush.',
        ],
        callIf: [
          _fever,
          'Sore throat, new cough, or other signs of infection',
        ],
      ),
    ],
  );

  // ── TC (docetaxel + cyclophosphamide), 21-day cycle ────────────────────────

  static const ExpectPack tcPack = ExpectPack(
    id: 'tc-breast',
    regimen: 'TC',
    version: '0.1',
    status: ContentStatus.draft,
    cycleLength: 21,
    cycleNotes: {
      1: 'This first cycle shows how your body reacts. Your team will use it to plan the next ones.',
      2: 'Hair loss is usually well under way. A head covering and gentle scalp care can help.',
      3: 'Fluid build-up, tingling and nail changes can build over the cycles. Tell your team early if you notice them. [Advisor to confirm]',
      4: 'This is the last cycle. Your care plan shows what comes next. [Advisor to confirm]',
    },
    cards: [
      ExpectCard(
        title: 'Treatment day and the day after',
        dayLabel: 'Days 1 to 2',
        dayStart: 1,
        dayEnd: 2,
        commonNow: [
          'Both drugs go into a vein on day 1. The visit is longer than the drip, with checks and waiting. [Hospital: typical time on site]',
          'If you were prescribed steroid tablets, you take them for 3 days, starting the day before treatment. They help prevent an allergic reaction and fluid build-up. Take them exactly as prescribed. [Hospital plan]',
        ],
        whatHelps: [
          'Tell your nurse straight away if you feel unwell during the drip, or notice pain, swelling or leaking where the drip goes in. [Advisor: confirm the list of signs]',
          'Bring a snack, something to read, and someone to go home with.',
          'If you are given anti-sickness tablets, take them at the times you were told.',
        ],
        callIf: [
          'You have trouble breathing, a rash, or swelling of the face after you leave the clinic [Advisor: confirm wording and number]',
          'Pain when passing urine, or blood in your urine',
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Fluid and pain window',
        dayLabel: 'Days 3 to 6',
        dayStart: 3,
        dayEnd: 6,
        commonNow: [
          'Aching joints and muscles are common in the days after docetaxel. If you had a growth-factor injection, bone pain is also common. [Hospital plan]',
          'Some people notice swollen ankles or weight gain from fluid. Mild nausea, loose stools and the start of mouth soreness are common.',
        ],
        whatHelps: [
          'Ask your team beforehand which pain medicine to use, and when. [Advisor: add the advice]',
          'Weigh yourself each day, at the same time. Tell your team if your weight goes up by [2 kg or more: advisor to confirm].',
          'Gentle movement and regular sips of fluid help. Rinse your mouth gently and use a soft toothbrush.',
        ],
        callIf: [
          'Aching that medicine does not help, or that stops you moving',
          'Weight up by [2 kg or more: advisor to confirm], or swelling together with breathlessness',
          'Loose stools that do not settle [Advisor: how many a day]',
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Lowest point of your blood counts',
        dayLabel: 'Days 7 to 14',
        dayStart: 7,
        dayEnd: 14,
        commonNow: [
          'This is when blood counts are usually at their lowest. The window used in Rehlah is days 7 to 14. [Advisor: confirm for TC] Infection risk is highest now. Tiredness and mouth soreness are common.',
        ],
        whatHelps: [
          'Take your temperature each day and any time you feel hot, shivery or unwell. [Advisor: how often]',
          'Avoid crowds and people with colds.',
          'Rinse your mouth gently with [hospital mouthwash]. Use a soft toothbrush.',
        ],
        callIf: [
          _fever,
          'Sore throat, new cough, or other signs of infection',
          'Mouth sores that make eating or drinking hard',
          'Unusual bruising, tiny red spots on arms or legs, or bleeding that will not stop',
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Recovery',
        dayLabel: 'Days 15 to 21',
        dayStart: 15,
        dayEnd: 21,
        commonNow: [
          'Counts usually start to recover and energy slowly returns. Swelling from fluid usually starts to ease.',
          'Hair: in cycle 1, hair loss often starts about 2 to 3 weeks after the first treatment. Your scalp may feel tender. [Hospital: scalp cooling available?]',
          'Tingling in the fingers or toes, and changes to nails and skin, can appear and may build up over the cycles.',
          _bloodTest,
        ],
        whatHelps: [
          'Ask for a wig or head covering before hair loss starts.',
          'Use a gentle shampoo and a soft brush.',
          'Keep nails short and moisturise hands and feet. [Advisor: add nail care advice]',
        ],
        callIf: [
          'Tingling or numbness that makes it hard to button clothes, hold things or walk',
          _fever,
          'Sore throat, new cough, or other signs of infection',
        ],
      ),
    ],
  );

  // ── CMF (cyclophosphamide + methotrexate + fluorouracil), 28-day cycle ─────

  static const ExpectPack cmfPack = ExpectPack(
    id: 'cmf-breast',
    regimen: 'CMF',
    version: '0.1',
    status: ContentStatus.draft,
    cycleLength: 28,
    cycleNotes: {
      1: 'This first cycle shows how your body reacts. Your team will use it to plan the next ones.',
      2: 'Hair thinning may be noticeable. Gentle hair care and a head covering can help.',
      4: 'It is common to feel more tired as the cycles go on.',
      5: 'It is common to feel more tired as the cycles go on.',
    },
    cards: [
      ExpectCard(
        title: 'First treatment days',
        dayLabel: 'Days 1 to 3',
        dayStart: 1,
        dayEnd: 3,
        commonNow: [
          'Methotrexate and fluorouracil go into a vein on day 1. If your cyclophosphamide is tablets, you start them today and take them for 14 days. [Hospital instructions: how and when to take them]',
          'Nausea is often milder than with other regimens. Tiredness and a sore mouth are the main effects. [Advisor to confirm wording]',
        ],
        whatHelps: [
          'Drink plenty of fluids every day while taking cyclophosphamide. This protects the bladder. [Advisor: confirm amount]',
          'Take anti-sickness tablets at the times you were told. Do not wait until you feel sick.',
          'Tell your nurse straight away if you feel unwell during the drip, or notice pain, swelling or leaking where the drip goes in.',
        ],
        callIf: [
          'Pain when passing urine, or blood in your urine',
          'You cannot keep fluids down',
          'You feel dizzy or faint',
        ],
      ),
      ExpectCard(
        title: 'The week after treatment',
        dayLabel: 'Days 4 to 7',
        dayStart: 4,
        dayEnd: 7,
        commonNow: [
          'Tiredness and mouth soreness are most noticeable this week. Loose stools or constipation are common. Food may taste different.',
        ],
        whatHelps: [
          'Rinse your mouth gently with [hospital mouthwash] and use a soft toothbrush. Good mouth care can make sore mouths milder.',
          'Small meals and regular sips of fluid.',
          'Rest when you need to, and keep taking cyclophosphamide tablets if prescribed.',
        ],
        callIf: [
          'Mouth sores that make eating or drinking hard',
          'Loose stools that do not settle [Advisor: how many a day]',
          _fever,
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Second treatment',
        dayLabel: 'Days 8 to 9',
        dayStart: 8,
        dayEnd: 9,
        commonNow: [
          'Day 8 is the second treatment of the cycle. Before it you will have a blood test to check your counts are high enough to continue. [Hospital: confirm blood test on day 8] If they are not, your doctor may wait. That is the doctor\'s decision. [Advisor to approve this sentence]',
          'Expect the same pattern as day 1: nausea and tiredness over the next days.',
        ],
        whatHelps: [
          'Take anti-sickness tablets at the times you were told.',
          'Keep drinking plenty of fluids.',
        ],
        callIf: [
          'Pain when passing urine, or blood in your urine',
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Lowest point of your blood counts',
        dayLabel: 'Days 10 to 18',
        dayStart: 10,
        dayEnd: 18,
        commonNow: [
          'This is when blood counts are usually at their lowest, after the day 8 treatment. The window used in Rehlah is days 10 to 18. [Advisor: confirm for CMF] Infection risk is highest now. It is often milder than with some other regimens, but you still need to check your temperature.',
        ],
        whatHelps: [
          'Take your temperature each day and any time you feel hot, shivery or unwell. [Advisor: how often]',
          'Avoid crowds and people with colds.',
          'Rinse your mouth gently and use a soft toothbrush.',
        ],
        callIf: [
          _fever,
          'Sore throat, new cough, or other signs of infection',
          'Mouth sores that make eating or drinking hard',
          'Unusual bruising, tiny red spots on arms or legs, or bleeding that will not stop',
          'You cannot keep fluids down',
        ],
      ),
      ExpectCard(
        title: 'Recovery and rest',
        dayLabel: 'Days 19 to 28',
        dayStart: 19,
        dayEnd: 28,
        commonNow: [
          'Counts usually recover and energy returns. You have about 10 days before the next cycle. This is a good time to rebuild your appetite.',
          'Hair thinning and changes to nails or skin can happen. Your periods may change or stop. [Advisor to confirm]',
          _bloodTest,
        ],
        whatHelps: [
          'Eat regular meals and drink well. [Advisor: add nutrition advice]',
          'Use a gentle shampoo and a soft brush.',
          'Sun protection: ask your team about sun care during treatment. [Advisor: add UAE-specific advice]',
        ],
        callIf: [
          _fever,
          'Sore throat, new cough, or other signs of infection',
        ],
      ),
    ],
  );
}
