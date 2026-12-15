// ─────────────────────────────────────────────────────────────────────────────
// Tips cards: food, activity and side effects.
//
// STATUS: PREVIEW ONLY. Every card is a DRAFT example for the founders to look
// at. None has been reviewed by a dietitian, a physiotherapist or the clinical
// advisor, so none may reach a real patient. Text in [square brackets] is for
// the hospital to fill in. Rating numbers and the survivor tips are EXAMPLES.
//
// Facts are paraphrased from the public sources named on each card. See
// claude/Rehlah_Food_Exercise_Side_Effects_Source_Register.md in the Project.
// Wording rules: say "common" and "many people find"; never "normal", "best"
// or "should"; no drug names; the app never says a symptom is safe.
// ─────────────────────────────────────────────────────────────────────────────

import '../utils/protocols.dart';

enum CareCardGroup { food, activity, sideEffects }

enum CardAccent { plum, sky, sage, teal, saffron }

/// One glanceable tip: an emoji and a few words.
class QuickTip {
  final String emoji;
  final String text;
  const QuickTip(this.emoji, this.text);
}

class CardSource {
  final String publisher;
  final String title;
  final String year;
  final String where;
  const CardSource(this.publisher, this.title, this.year, this.where);
}

class SurvivorTip {
  final String text;
  const SurvivorTip(this.text);
}

class CareCard {
  final String id;
  final CareCardGroup group;
  final String title;
  final String shortTitle;
  final String emoji;
  final CardAccent accent;
  final List<QuickTip> quick;
  final String trigger;
  final List<String> commonNow;
  final List<String> whatHelps;
  final List<String> callIf;
  final List<CardSource> sources;

  /// Safety cards are never rated or ranked, and the advisor signs them.
  final bool safetyCritical;

  /// Example rating numbers for the preview only. Shown only when the total
  /// reaches [CareCards.minRatings] and the card is not safety-critical.
  final int exampleHelped;
  final int exampleTotal;

  /// Of the example ratings, how many came from survivors (preview only).
  final int exampleSurvHelped;
  final int exampleSurvTotal;
  final SurvivorTip? exampleTip;

  const CareCard({
    required this.id,
    required this.group,
    required this.title,
    required this.shortTitle,
    required this.emoji,
    required this.accent,
    required this.quick,
    required this.trigger,
    required this.commonNow,
    required this.whatHelps,
    required this.callIf,
    required this.sources,
    this.safetyCritical = false,
    this.exampleHelped = 0,
    this.exampleTotal = 0,
    this.exampleSurvHelped = 0,
    this.exampleSurvTotal = 0,
    this.exampleTip,
  });
}


// ── Shared sources (each card still lists them on its own sources sheet) ─────
const _sCrukInfection = CardSource('Cancer Research UK',
    'Infection during or after cancer treatment', '2026',
    'Low-count timing; living at home');
const _sCrukDoce = CardSource('Cancer Research UK',
    'Docetaxel (Taxotere) drug page', '2026', 'Side effects and when to call');
const _sMacTc = CardSource('Macmillan Cancer Support', 'What is TC?', '2024',
    'Side effects and when to call. Page was due for review Nov 2026');
const _sMacCmf = CardSource('Macmillan Cancer Support', 'What is CMF?', '2025',
    'Side effects and when to call');
const _sAcsWbc = CardSource('American Cancer Society',
    'What to do for low white blood cell counts', '2026',
    'Everyday steps and warning signs');
const _sMdAnderson = CardSource('MD Anderson Cancer Center',
    'Cancer treatment side effect: joint pain', '2025', 'Self-help steps');
const _sKidNeuro = CardSource('Krebsinformationsdienst',
    'Nerve damage and hearing problems in cancer', '2026',
    'Self-care and safety tips');
const _sKidHair = CardSource('Krebsinformationsdienst',
    'Hair loss in chemotherapy', '2026', 'Timing, regrowth, scalp cooling');
const _sKidLong = CardSource('Krebsinformationsdienst',
    'Long-term survival and follow-up', '2026', 'Late effects and support');
const _sKidFatigue = CardSource('Krebsinformationsdienst',
    'Fatigue pages and information sheet', 'About 2025',
    'Light movement and pacing');
const _sKidHygiene = CardSource('Krebsinformationsdienst',
    'Hygiene and infection protection', 'About 2025',
    'Infection and fever advice');
const _sKidTaste = CardSource('Krebsinformationsdienst',
    'Taste changes in chemotherapy', '2025', 'Practical tips');
const _sBav = CardSource('Bavarian Cancer Society',
    'Nebenwirkungen der Tumortherapie: Hilfe zur Selbsthilfe', '2023',
    'Chapters on fatigue, skin, nerves and hair');
const _sBlue = CardSource('Deutsche Krebshilfe with Deutsche Krebsgesellschaft',
    'Ernährung bei Krebs (blue guide)', '2023', 'Nutrition and exercise chapters');
const _sDresden = CardSource('NCT/UCC Dresden, funded by Deutsche Krebshilfe',
    'Aktiv leben mit Krebs', 'Undated', 'Exercise and nutrition');
const _sAcsNausea = CardSource('American Cancer Society',
    'Getting help for nausea and vomiting (Arabic edition)', '2026',
    'Tips before treatment days and warning signs');
const _sGap = CardSource('Rehlah source register', 'Known gap in sources',
    '2026', 'See the register: this card still needs another source');

class CareCards {
  /// Placeholder for the advisor: fewest ratings before "X of Y" is shown.
  static const int minRatings = 30;

  /// Whether the preview shows the rating line for this card.
  static bool showsRatings(CareCard c) =>
      !c.safetyCritical && c.exampleTotal >= minRatings;

  static const List<CareCard> all = [
    CareCard(
      id: 'mouth-sores',
      exampleHelped: 23,
      exampleTotal: 32,
      exampleSurvHelped: 9,
      exampleSurvTotal: 11,
      group: CareCardGroup.sideEffects,
      title: 'Mouth sores: eating and drinking',
      shortTitle: 'Mouth sores',
      emoji: '🥣',
      accent: CardAccent.plum,
      quick: [
        QuickTip('🥣', 'Soft, mild food'),
        QuickTip('💧', 'Rinse with water often'),
        QuickTip('🥤', 'Sip drinks slowly'),
      ],
      trigger: 'Shown when you report mouth sores',
      commonNow: [
        'Sore spots in the mouth or throat are a common effect of chemotherapy.',
        'They can make eating and drinking uncomfortable for a few days.',
      ],
      whatHelps: [
        'Choose soft, mild food in small portions. Many people avoid very hot, spicy, salty, sour or crumbly food.',
        'Rinse your mouth with plain water or salt water several times a day, and brush gently with a soft brush.',
        'Sip drinks slowly. Avoid smoking and alcohol.',
        'Ask your team if a mouthwash or cooling (such as ice chips) is part of your plan: [hospital to confirm].',
      ],
      callIf: [
        'The pain is strong',
        'You cannot eat or drink enough: [hospital to confirm]',
        'You have a fever of [hospital threshold] or more',
      ],
      sources: [
        CardSource('Krebsinformationsdienst (German Cancer Research Center)',
            'Information sheet: mucositis in cancer treatment', '2026',
            'Mouth care and foods to avoid'),
        CardSource('Bavarian Cancer Society',
            'Nebenwirkungen der Tumortherapie: Hilfe zur Selbsthilfe', '2023',
            'Section 1.7, pp. 28 to 29'),
        CardSource('Deutsche Krebshilfe with Deutsche Krebsgesellschaft',
            'Ernährung bei Krebs (blue guide)', '2023', 'pp. 51 to 52'),
      ],
      exampleTip: SurvivorTip(
          'I kept a small bottle of cool water with me and sipped between bites.'),
    ),
    CareCard(
      id: 'nausea',
      exampleHelped: 27,
      exampleTotal: 36,
      exampleSurvHelped: 10,
      exampleSurvTotal: 12,
      group: CareCardGroup.sideEffects,
      title: 'Feeling sick: what many people try',
      shortTitle: 'Feeling sick',
      emoji: '🌿',
      accent: CardAccent.sky,
      quick: [
        QuickTip('🍽️', 'Small meals, often'),
        QuickTip('🧊', 'Cool sips all day'),
        QuickTip('🌬️', 'Fresh air, fewer smells'),
      ],
      trigger: 'Shown when you report nausea',
      commonNow: [
        'Feeling sick is common for some days after chemotherapy. Some people vomit and many do not.',
      ],
      whatHelps: [
        'Eat small amounts often instead of large meals. Mild, cool or dry food such as plain yoghurt, crackers, banana or toast is what many people try.',
        'Take small sips of still water or lightly sweetened tea through the day.',
        'Fresh air and an airy room can help if smells bother you. If you can, let someone else cook.',
        'Many people avoid eating a favourite food just before chemo, so it does not become linked with feeling sick.',
        'Take your anti-sickness medicine the way your team told you, and tell them if it is not enough.',
      ],
      callIf: [
        'You vomit several times over several days',
        'You cannot keep drinks down',
        'You are very thirsty, your lips are dry, or you feel dizzy',
        'You have a fever of [hospital threshold] or more',
      ],
      sources: [
        CardSource('Krebsinformationsdienst (German Cancer Research Center)',
            'Übelkeit und Erbrechen während der Krebstherapie',
            'Page updated July 2026', 'Self-help tips and warning signs'),
        CardSource('Bavarian Cancer Society',
            'Nebenwirkungen der Tumortherapie: Hilfe zur Selbsthilfe', '2023',
            'Section 1.3, pp. 22 to 23'),
        CardSource('Deutsche Krebshilfe with Deutsche Krebsgesellschaft',
            'Ernährung bei Krebs (blue guide)', '2023', 'pp. 45 to 47'),
      ],
      exampleTip: SurvivorTip(
          'A cold glass of lemon water made food smell less strong for me.'),
    ),
    CareCard(
      id: 'rest-or-ask',
      group: CareCardGroup.activity,
      title: 'Staying active: when to rest and when to ask first',
      shortTitle: 'Stay active',
      emoji: '🚶‍♀️',
      accent: CardAccent.sage,
      quick: [
        QuickTip('🚶‍♀️', 'Short walks count'),
        QuickTip('😌', 'Rest days count too'),
        QuickTip('🩺', 'Unwell? Ask first'),
      ],
      trigger: 'Shown on every cycle day',
      safetyCritical: true,
      commonNow: [
        'Gentle movement is often possible during chemotherapy, but not on every day.',
        'Short walks count. Rest days are part of the plan, and missing a session because of treatment is not a failure.',
      ],
      whatHelps: [
        'Start small, such as a short walk, and build up slowly as your body allows.',
        'Ask your care team before exercising if you have an infection, low blood counts [hospital to confirm], pain that has not been explained, heart or joint problems, or weight loss you did not plan.',
        'On a day with fever or infection, rest and call your team instead of exercising.',
        'A physiotherapist can make a plan that fits you. Ask your team for a referral.',
      ],
      callIf: [
        'You have a fever of [hospital threshold] or more',
        'You have new or strong pain that has not been explained',
        '[Hospital to add its own stop signs]',
      ],
      sources: [
        CardSource('NCT/UCC Dresden, funded by Deutsche Krebshilfe',
            'Aktiv leben mit Krebs', 'Undated', 'p. 19 (when to ask first)'),
        CardSource('Deutsche Krebshilfe with Deutsche Krebsgesellschaft',
            'Ernährung bei Krebs (blue guide)', '2023',
            'Exercise chapter, pp. 90 to 95'),
        CardSource('Krebsinformationsdienst (German Cancer Research Center)',
            'Hygiene and infection protection', 'About 2025',
            'Fever or infection: rest and see the team'),
      ],
    ),
    // ── Added for the test patients (draft) ──────────────────────────────────
    CareCard(
      id: 'low-counts',
      group: CareCardGroup.sideEffects,
      title: 'Low-count days: protecting yourself',
      shortTitle: 'Low-count days',
      emoji: '🛡️',
      accent: CardAccent.saffron,
      quick: [
        QuickTip('🧼', 'Wash hands often'),
        QuickTip('🍳', 'Cook food through'),
        QuickTip('🌡️', 'Know your call number'),
      ],
      trigger: 'Shown around your low-count days',
      safetyCritical: true,
      commonNow: [
        'About 7 to 14 days after treatment, your white blood cells are often at their lowest. Your team may call this the nadir.',
        'Low counts cause no symptoms, so you can feel well and still catch infections more easily.',
        'Dates differ from person to person. Your own team confirms yours: [hospital to confirm].',
      ],
      whatHelps: [
        'Wash your hands often, brush your teeth twice a day, and keep cuts clean and dry.',
        'Cook meat through, wash fruit and vegetables, and skip buffets and food past its date.',
        'Keep pets from licking your face. Ask your team which vaccines you need and when.',
        'Crowds and masks: your hospital will tell you what it advises: [hospital to confirm].',
      ],
      callIf: [
        'Your temperature is [hospital threshold] or more, or below [hospital low threshold]',
        'You feel unwell, even if your temperature is not raised',
        'You have chills, a cough, pain when passing urine, or sores in your mouth',
      ],
      sources: [_sCrukInfection, _sAcsWbc, _sKidHygiene],
    ),
    CareCard(
      id: 'when-to-call',
      group: CareCardGroup.sideEffects,
      title: 'Fever and other signs: when to call',
      shortTitle: 'When to call',
      emoji: '📞',
      accent: CardAccent.saffron,
      quick: [
        QuickTip('🌡️', 'Fever? Call right away'),
        QuickTip('😷', 'Chills or cough? Call'),
        QuickTip('🚑', 'Emergency? Call [number]'),
      ],
      trigger: 'Shown on every cycle day',
      safetyCritical: true,
      commonNow: [
        'During chemotherapy, an infection can become serious quickly. Your team would rather hear from you early.',
        'This app cannot tell you whether something is an infection. Only your care team can.',
      ],
      whatHelps: [
        'Keep a thermometer at home and check your temperature if you feel unwell.',
        'Keep your care team number where you can find it fast: [hospital phone].',
        'Say that you are having chemotherapy when you call or go to an emergency room.',
      ],
      callIf: [
        'You have a fever of [hospital threshold] or more',
        'You have chills, a fast heartbeat, breathing trouble or a new cough',
        'You have new confusion or chest pain: go to emergency care now [hospital emergency number]',
      ],
      sources: [_sAcsWbc, _sCrukInfection, _sCrukDoce, _sMacTc],
    ),
    CareCard(
      id: 'joint-aches',
      exampleHelped: 14,
      exampleTotal: 22,
      exampleSurvHelped: 3,
      exampleSurvTotal: 5,
      group: CareCardGroup.sideEffects,
      title: 'Aches in muscles and joints after treatment',
      shortTitle: 'Aches and pains',
      emoji: '🛁',
      accent: CardAccent.plum,
      quick: [
        QuickTip('🛁', 'A warm bath may help'),
        QuickTip('🧘', 'Gentle stretching daily'),
        QuickTip('📞', 'Tell your team'),
      ],
      trigger: 'Shown in the days after treatment with some drugs',
      commonNow: [
        'Aches in muscles and joints are a common effect of some chemotherapy drugs.',
        'They may last a few days after treatment, then ease.',
      ],
      whatHelps: [
        'A warm bath and rest help some people.',
        'Gentle, low-impact movement and stretching each day.',
        'If you use a heating pad, use it carefully and never fall asleep with it on. Ask your team first if you have skin problems or low blood counts.',
        'Ask your team which pain relief they advise. Please do not start your own.',
      ],
      callIf: [
        'The pain does not ease or is strong',
        'You have chest pain: tell your team straight away',
        'Aches come with a fever of [hospital threshold] or more, or you feel unwell',
      ],
      sources: [_sMacTc, _sCrukDoce, _sMdAnderson, _sGap],
    ),
    CareCard(
      id: 'tingling',
      exampleHelped: 26,
      exampleTotal: 38,
      exampleSurvHelped: 11,
      exampleSurvTotal: 15,
      group: CareCardGroup.sideEffects,
      title: 'Tingling or numbness in hands and feet',
      shortTitle: 'Tingling hands and feet',
      emoji: '🧤',
      accent: CardAccent.sky,
      quick: [
        QuickTip('🧤', 'Check hands and feet'),
        QuickTip('👟', 'Wear stable shoes'),
        QuickTip('📞', 'Tell your team early'),
      ],
      trigger: 'Shown when you report tingling or numbness',
      commonNow: [
        'Tingling or numbness in the fingers and toes is a common effect of some chemotherapy drugs.',
        'It is often temporary and may ease slowly after treatment. For some people it lasts longer.',
      ],
      whatHelps: [
        'Dress warmly if cold brings it on, and check your hands and feet for sore spots.',
        'Take care with nail scissors and sharp tools, and check bath water with a thermometer.',
        'Wear stable shoes and keep floors clear to avoid trips.',
        'Balance exercises may help. Start them with guidance.',
        'Ask your team before taking vitamins or supplements.',
        'Cooling gloves are used in some hospitals: [hospital to confirm].',
      ],
      callIf: [
        'Walking or fine tasks like buttons get harder',
        'The tingling or pain is getting stronger',
        'The skin around a nail is sore and swollen',
      ],
      sources: [_sKidNeuro, _sMacTc, _sCrukDoce, _sBav],
    ),
    CareCard(
      id: 'swelling',
      exampleHelped: 17,
      exampleTotal: 26,
      exampleSurvHelped: 4,
      exampleSurvTotal: 6,
      group: CareCardGroup.sideEffects,
      title: 'Swelling and extra fluid',
      shortTitle: 'Swelling and fluid',
      emoji: '💧',
      accent: CardAccent.sky,
      quick: [
        QuickTip('⚖️', 'Notice weight gain'),
        QuickTip('🦵', 'Check ankles and face'),
        QuickTip('📞', 'Swollen? Call your team'),
      ],
      trigger: 'Shown in the days after treatment with some drugs',
      commonNow: [
        'Some chemotherapy drugs, such as docetaxel, can make the body hold extra fluid.',
        'Swelling may show in the ankles, legs, hands, arms or face. It usually eases after treatment ends.',
      ],
      whatHelps: [
        'Take any steroid tablets exactly as your team told you. Tell your nurse if you missed a dose.',
        'Notice if rings, shoes or clothes feel tighter, or your weight goes up quickly.',
        'Swelling in the arm on the side of your surgery: mention it too.',
      ],
      callIf: [
        'You gain weight or have swelling in your face, legs or ankles: call the hospital line [hospital phone]',
        'Swelling comes with breathlessness or chest pain: go to emergency care now',
        'The swelling is sudden',
      ],
      sources: [_sMacTc, _sCrukDoce, _sMacCmf],
    ),
    CareCard(
      id: 'hair-loss',
      exampleHelped: 33,
      exampleTotal: 41,
      exampleSurvHelped: 14,
      exampleSurvTotal: 16,
      group: CareCardGroup.sideEffects,
      title: 'Hair loss: what to expect and what helps',
      shortTitle: 'Hair loss',
      emoji: '🧣',
      accent: CardAccent.plum,
      quick: [
        QuickTip('🧢', 'Cover or protect your scalp'),
        QuickTip('☀️', 'Sun cream, SPF 30+'),
        QuickTip('🌱', 'Hair usually grows back'),
      ],
      trigger: 'Shown in the first cycles',
      commonNow: [
        'Many chemotherapy drugs cause hair loss, often starting 2 to 3 weeks after the first treatment. Eyebrows, eyelashes and body hair may go too.',
        'Hair usually starts to grow back 3 to 6 months after the last treatment. It may come back softer, curlier or a different colour.',
      ],
      whatHelps: [
        'Protect your scalp from sun with SPF 30 or higher, or a head covering, and from cold with a hat or scarf.',
        'Use a mild shampoo and a soft brush.',
        'A wig, scarf, cap or nothing at all: it is your choice. Some people choose before the hair goes.',
        'Scalp cooling is offered in some hospitals: [hospital to confirm]. Results vary.',
        'It can help to talk. Ask your team or a survivor how it felt for them.',
      ],
      callIf: [
        'Your scalp is very sore, red or has sores',
        'How you look is weighing on you and you want to talk to someone',
      ],
      sources: [_sKidHair, _sMacTc, _sCrukDoce, _sBav],
    ),
    CareCard(
      id: 'eyes-skin',
      exampleHelped: 19,
      exampleTotal: 27,
      exampleSurvHelped: 5,
      exampleSurvTotal: 7,
      group: CareCardGroup.sideEffects,
      title: 'Eyes, skin and sun',
      shortTitle: 'Eyes, skin and sun',
      emoji: '👁️',
      accent: CardAccent.sky,
      quick: [
        QuickTip('👁️', 'Watery eyes are common'),
        QuickTip('☀️', 'Sun cream, SPF 30+'),
        QuickTip('🧴', 'Gentle skin care'),
      ],
      trigger: 'Shown in the first cycles',
      commonNow: [
        'With some chemotherapy, eyes may water or feel sore.',
        'Skin may get dry, rashy, darker or more sensitive to sun.',
      ],
      whatHelps: [
        'Use sun cream with SPF 30 or higher, and cover up in strong sun.',
        'Choose gentle, unscented skin care and short lukewarm showers.',
        'Ask your team before using eye drops or creams.',
        'Brush with a soft toothbrush. A sore mouth is common too.',
      ],
      callIf: [
        'Your eyes are red or painful, or your vision changes',
        'You have a new rash that spreads or hurts',
        'Mouth sores stop you eating or drinking',
      ],
      sources: [_sMacCmf, _sMacTc, _sBav],
    ),
    CareCard(
      id: 'after-infusion',
      exampleHelped: 21,
      exampleTotal: 29,
      exampleSurvHelped: 6,
      exampleSurvTotal: 8,
      group: CareCardGroup.sideEffects,
      title: 'The first days after your infusion',
      shortTitle: 'After your infusion',
      emoji: '🏥',
      accent: CardAccent.teal,
      quick: [
        QuickTip('🍽️', 'Eat something light'),
        QuickTip('💧', 'Sip drinks slowly'),
        QuickTip('🗣️', 'Tell the nurse early'),
      ],
      trigger: 'Shown in the first days after treatment',
      commonNow: [
        'In the first hours after some infusions, people feel dizzy, notice a metallic taste or feel pressure in the sinuses. It often passes within hours.',
        'Feeling tired or sick in the first days is common.',
      ],
      whatHelps: [
        'Tell your nurse how you feel while you are still at the hospital.',
        'Eat a light meal or snack before treatment days, then small meals often.',
        'Take your anti-sickness medicine the way your team told you.',
        'Let family and friends help with shopping and cooking.',
      ],
      callIf: [
        'You vomit several times over several days',
        'You cannot keep drinks down',
        'You have a fever of [hospital threshold] or more',
      ],
      sources: [
        _sMacCmf,
        CardSource('The Christie NHS Foundation Trust', 'CMF patient leaflet',
            'Undated', 'Immediate effects. Seen in a search result only'),
        _sAcsNausea,
      ],
    ),
    CareCard(
      id: 'recovery',
      exampleHelped: 30,
      exampleTotal: 39,
      exampleSurvHelped: 13,
      exampleSurvTotal: 15,
      group: CareCardGroup.activity,
      title: 'Recovery week: getting your energy back',
      shortTitle: 'Recovery week',
      emoji: '🌤️',
      accent: CardAccent.sage,
      quick: [
        QuickTip('🚶‍♀️', 'Short, gentle walks'),
        QuickTip('😴', 'Rest when you need'),
        QuickTip('🥗', 'Eat and drink well'),
      ],
      trigger: 'Shown in the second half of your cycle',
      commonNow: [
        'Tiredness is common and can last for weeks. It is often strongest near the end of treatment.',
        'A little movement and regular meals help many people feel steadier.',
      ],
      whatHelps: [
        'Pace yourself: do a little, then rest.',
        'Short walks and gentle movement often help with tiredness.',
        'Eat regular meals and drink enough.',
        'Keep a short diary of tiredness and sleep to share with your team.',
      ],
      callIf: [
        'Tiredness stops you doing daily tasks',
        'You have a fever of [hospital threshold] or more',
        'You feel breathless or dizzy at rest',
      ],
      sources: [_sMacTc, _sCrukDoce, _sKidFatigue, _sBav],
    ),
    CareCard(
      id: 'tiredness',
      exampleHelped: 41,
      exampleTotal: 54,
      exampleSurvHelped: 17,
      exampleSurvTotal: 20,
      group: CareCardGroup.sideEffects,
      title: 'Tiredness: pacing your day',
      shortTitle: 'Tiredness',
      emoji: '😴',
      accent: CardAccent.plum,
      quick: [
        QuickTip('⏸️', 'Short rests, often'),
        QuickTip('🚶‍♀️', 'A short walk helps many'),
        QuickTip('📓', 'Keep a tiredness diary'),
      ],
      trigger: 'Shown through your treatment',
      commonNow: [
        'Feeling very tired is one of the most common effects of chemotherapy.',
        'Rest alone does not always ease it. Light movement often helps more.',
      ],
      whatHelps: [
        'Plan the day around your energy and do what matters most first.',
        'Take short, gentle walks that fit how you feel.',
        'Keep a regular sleep routine and try relaxation exercises.',
        'Do not drive if you feel sleepy.',
      ],
      callIf: [
        'Tiredness stops you doing daily tasks',
        'It does not ease after treatment ends',
        'Sleep does not refresh you',
      ],
      sources: [_sKidFatigue, _sMacTc, _sBav, _sDresden],
    ),
    CareCard(
      id: 'eating-basics',
      exampleHelped: 28,
      exampleTotal: 37,
      exampleSurvHelped: 10,
      exampleSurvTotal: 12,
      group: CareCardGroup.food,
      title: 'Eating during chemotherapy: the basics',
      shortTitle: 'Eating well',
      emoji: '🍽️',
      accent: CardAccent.teal,
      quick: [
        QuickTip('🍽️', 'Eat what you enjoy'),
        QuickTip('🥣', 'Small meals, often'),
        QuickTip('⚖️', 'Keep weight steady'),
      ],
      trigger: 'Shown through your treatment',
      commonNow: [
        'Many people find eating hard during chemotherapy. The aim is to eat enough, not to lose weight.',
        'Healthy eating is the same as for everyone: varied, and adjusted to how you feel.',
      ],
      whatHelps: [
        'Eat what you enjoy and tolerate, in small portions.',
        'Make food look inviting, and do not force foods you dislike.',
        'On low-appetite days, eating what you fancy is fine for a while.',
        'Ask for a dietitian if your weight is dropping: [hospital to confirm how].',
      ],
      callIf: [
        'You are losing weight without trying',
        'You have not been able to eat for [hospital to confirm] days',
        'You cannot keep drinks down',
      ],
      sources: [_sBlue, _sDresden],
    ),
    CareCard(
      id: 'drinking',
      exampleHelped: 24,
      exampleTotal: 31,
      exampleSurvHelped: 8,
      exampleSurvTotal: 10,
      group: CareCardGroup.food,
      title: 'Drinking enough',
      shortTitle: 'Drinking enough',
      emoji: '💧',
      accent: CardAccent.teal,
      quick: [
        QuickTip('💧', 'Sip all day'),
        QuickTip('🍵', 'Water or unsweetened tea'),
        QuickTip('📞', 'Ask your daily amount'),
      ],
      trigger: 'Shown through your treatment',
      commonNow: [
        'Drinking enough helps when you feel sick, have diarrhoea or have a sore mouth.',
        'How much is right for you depends on your treatment: [hospital to confirm].',
      ],
      whatHelps: [
        'Sip small amounts often if eating is hard.',
        'Water and unsweetened tea are what many people choose. Fizzy drinks can upset a sore mouth or stomach.',
        'In hot weather you may need more. Ask your team.',
      ],
      callIf: [
        'You pass little urine, or it is dark yellow',
        'You feel dizzy, very thirsty, or your lips are dry',
        'You cannot keep drinks down',
      ],
      sources: [_sBlue, _sBav],
    ),
    CareCard(
      id: 'taste',
      exampleHelped: 22,
      exampleTotal: 33,
      exampleSurvHelped: 9,
      exampleSurvTotal: 12,
      group: CareCardGroup.food,
      title: 'Taste changes',
      shortTitle: 'Taste changes',
      emoji: '🍋',
      accent: CardAccent.teal,
      quick: [
        QuickTip('🍋', 'Try sour or herbs'),
        QuickTip('🍴', 'Plastic cutlery helps some'),
        QuickTip('🍗', 'Poultry instead of red meat'),
      ],
      trigger: 'Shown when you report taste changes',
      commonNow: [
        'Food may taste metallic, bland or just different. This can last hours to months, and usually fades after treatment.',
      ],
      whatHelps: [
        'Plastic or wooden cutlery can help with a metallic taste.',
        'Herbs, lemon or mild spices can lift flavour. Strong or sour tastes work for some people.',
        'If red meat tastes off, many people try poultry or marinated meat.',
        'Sugar-free sweets or gum can help a dry mouth.',
      ],
      callIf: [
        'Taste changes make you stop eating',
        'You are losing weight without trying',
        'Taste does not return after treatment ends',
      ],
      sources: [_sKidTaste, _sBlue, _sCrukDoce],
    ),
    CareCard(
      id: 'food-safety',
      group: CareCardGroup.food,
      title: 'Food safety at home when counts are low',
      shortTitle: 'Food safety',
      emoji: '🍳',
      accent: CardAccent.saffron,
      quick: [
        QuickTip('🧼', 'Wash hands and food'),
        QuickTip('🍳', 'Cook food through'),
        QuickTip('🥛', 'Skip raw milk and eggs'),
      ],
      trigger: 'Shown around your low-count days',
      safetyCritical: true,
      commonNow: [
        'When your blood counts are low, germs in food can make you ill more easily.',
        'Experts do not agree on how strict a diet needs to be. Your hospital sets its own advice: [hospital to confirm].',
      ],
      whatHelps: [
        'Wash hands, boards and knives, and keep raw meat apart from other food.',
        'Cook meat and eggs through, and wash fruit and vegetables.',
        'Many centres advise skipping raw or unpasteurised milk products, raw eggs, raw fish, raw sprouts and salad bars when counts are very low: [hospital to confirm].',
        'Keep leftovers cold and eat them within a day.',
      ],
      callIf: [
        'You have vomiting or diarrhoea after eating',
        'You have a fever of [hospital threshold] or more',
        'Stomach pain does not ease',
      ],
      sources: [_sBlue, _sAcsWbc, _sKidHygiene],
    ),
    CareCard(
      id: 'gentle-activity',
      exampleHelped: 35,
      exampleTotal: 44,
      exampleSurvHelped: 15,
      exampleSurvTotal: 17,
      group: CareCardGroup.activity,
      title: 'Moving a little during treatment',
      shortTitle: 'Move a little',
      emoji: '🚶‍♀️',
      accent: CardAccent.sage,
      quick: [
        QuickTip('🚶‍♀️', 'Start with a short walk'),
        QuickTip('🧘', 'Add gentle stretching'),
        QuickTip('🗓️', 'Plan rest days too'),
      ],
      trigger: 'Shown through your treatment',
      commonNow: [
        'Gentle activity during chemotherapy is common, and many people find it helps with tiredness.',
        'Any movement counts. Missing a session because of treatment is not a failure.',
      ],
      whatHelps: [
        'Start with a short walk and add a little when you feel able.',
        'Walking, Nordic walking, gentle swimming and stretching are what many people try.',
        'Plan rest days. Ask your team how much is right for you: [hospital to confirm].',
        'A physiotherapist can make a plan for you. Ask your team for a referral.',
      ],
      callIf: [
        'You feel unwell or have a fever of [hospital threshold] or more: rest and call',
        'You have strong pain that has not been explained',
        'You feel dizzy or breathless at rest',
      ],
      sources: [_sBlue, _sDresden, _sKidFatigue],
    ),
    CareCard(
      id: 'follow-up',
      exampleHelped: 25,
      exampleTotal: 32,
      exampleSurvHelped: 12,
      exampleSurvTotal: 14,
      group: CareCardGroup.activity,
      title: 'After treatment: follow-up and healthy habits',
      shortTitle: 'After treatment',
      emoji: '🌱',
      accent: CardAccent.sage,
      quick: [
        QuickTip('🗓️', 'Keep follow-up visits'),
        QuickTip('🚶‍♀️', 'Stay gently active'),
        QuickTip('🗣️', 'Report lingering effects'),
      ],
      trigger: 'Shown after treatment ends',
      commonNow: [
        'After treatment, follow-up visits continue for years. Your team sets the plan: [hospital to confirm].',
        'Some effects can linger, such as tiredness, trouble concentrating, tingling, low mood or pain.',
      ],
      whatHelps: [
        'Keep your follow-up visits and bring a list of questions.',
        'Many people find regular movement and balanced eating help them feel stronger.',
        'If you smoke, ask your team for help stopping.',
        'Counselling and survivor groups can help with the emotional side.',
      ],
      callIf: [
        'You notice a new lump, pain or symptom that does not go away',
        'Tiredness, low mood or worry is getting in the way of daily life',
        'Anything else worries you',
      ],
      sources: [_sKidLong, _sBlue],
    ),
    CareCard(
      id: 'recurrence-worry',
      exampleHelped: 29,
      exampleTotal: 35,
      exampleSurvHelped: 13,
      exampleSurvTotal: 15,
      group: CareCardGroup.sideEffects,
      title: 'Worries about the cancer coming back',
      shortTitle: 'Worries about it returning',
      emoji: '💛',
      accent: CardAccent.plum,
      quick: [
        QuickTip('💛', 'Many people feel this'),
        QuickTip('🗣️', 'Talk to someone'),
        QuickTip('📓', 'Write your questions'),
      ],
      trigger: 'Shown after treatment ends',
      commonNow: [
        'Worry that the cancer may come back is common after treatment, and often grows around check-ups.',
        'It is an understandable feeling. It does not mean you are doing anything wrong.',
      ],
      whatHelps: [
        'Share the worry with your team, a counsellor or a survivor you trust.',
        'Write down your questions before follow-up visits.',
        'Psychological support can help you cope. Ask your team for a referral.',
      ],
      callIf: [
        'Worry or low mood stops you sleeping or doing daily things',
        'You feel hopeless or think about harming yourself: contact your team or emergency services right away',
      ],
      sources: [
        CardSource('gesundheit.gv.at (Austrian health portal)',
            'Breast cancer: rehabilitation and follow-up', 'Undated',
            'Fear of recurrence and psychological support. Seen in a search result only'),
        _sKidLong,
        _sGap,
      ],
    ),
    CareCard(
      id: 'periods-fertility',
      group: CareCardGroup.sideEffects,
      title: 'Periods, fertility and pregnancy',
      shortTitle: 'Periods and pregnancy',
      emoji: '🌸',
      accent: CardAccent.saffron,
      quick: [
        QuickTip('🗣️', 'Ask your team early'),
        QuickTip('🩸', 'Periods may change'),
        QuickTip('📋', 'Ask about contraception'),
      ],
      trigger: 'Shown through your treatment',
      safetyCritical: true,
      commonNow: [
        'Some chemotherapy changes periods. They may become irregular or stop, and menopause may start earlier.',
        'Your team advises avoiding pregnancy during treatment and for some time after, and not breastfeeding during treatment.',
      ],
      whatHelps: [
        'Ask your team about contraception that suits you, and how long to wait afterwards.',
        'If fertility matters to you, ask about options before treatment starts.',
        'Hot flushes, mood or sleep changes can happen. Tell your team.',
      ],
      callIf: [
        'You think you may be pregnant',
        'You have heavy or unusual bleeding: [hospital to confirm]',
        'You have questions you would rather ask in private: ask for a private moment with your team',
      ],
      sources: [
        _sMacCmf,
        CardSource('NHS', 'Chemotherapy: side effects', '2026',
            'Fertility and contraception. Seen in a search result only'),
      ],
    ),
  ];


  /// Which cards to put first for the patient's situation today.
  /// Preview rule set that mirrors the register's trigger map; the clinical
  /// advisor decides the real triggers.
  static List<String> idsFor({
    required bool monitoring,
    required BreastProtocol protocol,
    required int day,
    required bool taxolPhase,
    required bool nadir,
    required bool nadirSoon,
  }) {
    if (monitoring) {
      return ['follow-up', 'recurrence-worry', 'gentle-activity',
          'eating-basics', 'periods-fertility'];
    }
    if (nadir) {
      final extra = protocol == BreastProtocol.cmf
          ? 'eyes-skin'
          : protocol == BreastProtocol.tc ? 'swelling' : 'tiredness';
      return ['low-counts', 'when-to-call', 'food-safety', 'mouth-sores',
          extra];
    }
    if (nadirSoon) {
      return ['low-counts', 'food-safety', 'mouth-sores', 'nausea',
          'tiredness'];
    }
    if (day >= 15) {
      return ['recovery', 'gentle-activity', 'tiredness', 'eating-basics'];
    }
    switch (protocol) {
      case BreastProtocol.act:
        return taxolPhase
            ? ['joint-aches', 'tingling', 'tiredness', 'gentle-activity',
                'hair-loss']
            : ['nausea', 'drinking', 'taste', 'tiredness', 'eating-basics'];
      case BreastProtocol.tc:
        return ['swelling', 'joint-aches', 'drinking', 'tiredness',
            'hair-loss'];
      case BreastProtocol.cmf:
        return ['after-infusion', 'nausea', 'eyes-skin', 'drinking',
            'mouth-sores'];
    }
  }

  static CareCard? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<CareCard> inGroup(CareCardGroup g) =>
      all.where((c) => c.group == g).toList();
}
