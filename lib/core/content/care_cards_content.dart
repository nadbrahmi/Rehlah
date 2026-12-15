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

enum CareCardGroup { food, activity, sideEffects }

enum CardAccent { plum, sky, sage }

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
    this.exampleTip,
  });
}

class CareCards {
  /// Placeholder for the advisor: fewest ratings before "X of Y" is shown.
  static const int minRatings = 30;

  static const List<CareCard> all = [
    CareCard(
      id: 'mouth-sores',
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
      exampleHelped: 23,
      exampleTotal: 32,
      exampleTip: SurvivorTip(
          'I kept a small bottle of cool water with me and sipped between bites.'),
    ),
    CareCard(
      id: 'nausea',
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
      exampleHelped: 27,
      exampleTotal: 36,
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
        QuickTip('😌', 'Rest days are part of it'),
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
  ];

  static CareCard? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<CareCard> inGroup(CareCardGroup g) =>
      all.where((c) => c.group == g).toList();
}
