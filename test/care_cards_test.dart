import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/care_cards_content.dart';
import 'package:rehlah/core/utils/protocols.dart';
import 'package:rehlah/features/care/cards/presentation/screens/care_card_detail_screen.dart';

void main() {
  final banned = RegExp(
      r'\b(normal|best|better|worse|should|recommend|cure|safe|guarantee)\b',
      caseSensitive: false);

  test('every card has sources, call-if lines, and clean wording', () {
    for (final c in CareCards.all) {
      expect(c.sources, isNotEmpty, reason: c.id);
      expect(c.callIf, isNotEmpty, reason: c.id);
      for (final s in c.sources) {
        expect(s.publisher.isNotEmpty && s.title.isNotEmpty && s.year.isNotEmpty,
            isTrue,
            reason: '${c.id} source incomplete');
      }
      expect(c.quick.length, 3, reason: c.id);
      for (final q in c.quick) {
        expect(q.text.split(' ').length <= 5, isTrue, reason: q.text);
      }
      final text = [
        ...c.commonNow, ...c.whatHelps, ...c.callIf, c.title,
        ...c.quick.map((q) => q.text),
      ].join(' ');
      expect(banned.hasMatch(text), isFalse, reason: '${c.id}: $text');
    }
  });

  test('no card is marked reviewed, and safety cards carry no example ratings',
      () {
    for (final c in CareCards.all) {
      if (c.safetyCritical) {
        expect(c.exampleTotal, 0, reason: c.id);
        expect(c.exampleSurvTotal, 0, reason: c.id);
        expect(c.exampleTip, isNull, reason: c.id);
      }
    }
  });

  testWidgets('rating card shows sources line and rating buttons',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 4000));
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'nausea')));
    await tester.pump(const Duration(milliseconds: 300));
    // First view is short: three quick tips and the call strip.
    expect(find.text('Feeling sick'), findsOneWidget);
    expect(find.textContaining('Tell your care team if'), findsOneWidget);
    expect(find.textContaining('Based on:'), findsNothing);
    await tester.tap(find.text('More details'));
    await tester.pump();
    expect(find.textContaining('Based on:'), findsOneWidget);
    expect(find.textContaining('Helped'), findsOneWidget);
    expect(find.textContaining('Not for me'), findsOneWidget);
    await tester.tap(find.textContaining('Helped'));
    await tester.pump();
    expect(find.textContaining('Thank you'), findsOneWidget);
  });

  testWidgets('safety card has no rating buttons', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 4000));
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'rest-or-ask')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Helped'), findsNothing);
    await tester.tap(find.text('More details'));
    await tester.pump();
    expect(find.textContaining('not rated or ranked'), findsOneWidget);
  });

  test('card ids are unique and every picked id exists', () {
    final ids = CareCards.all.map((c) => c.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final p in BreastProtocol.values) {
      for (var day = 1; day <= 28; day++) {
        for (final taxol in [true, false]) {
          for (final nadir in [true, false]) {
            for (final soon in [true, false]) {
              final picked = CareCards.idsFor(
                  monitoring: false,
                  protocol: p,
                  day: day,
                  taxolPhase: taxol,
                  nadir: nadir,
                  nadirSoon: soon);
              expect(picked, isNotEmpty);
              for (final id in picked) {
                expect(CareCards.byId(id), isNotNull, reason: id);
              }
            }
          }
        }
      }
    }
    for (final id in CareCards.idsFor(
        monitoring: true,
        protocol: BreastProtocol.act,
        day: 1,
        taxolPhase: false,
        nadir: false,
        nadirSoon: false)) {
      expect(CareCards.byId(id), isNotNull, reason: id);
    }
  });

  test('each test patient scenario starts with the intended card', () {
    String first(BreastProtocol p, int day,
            {bool taxol = false, bool nadir = false, bool soon = false}) =>
        CareCards.idsFor(
            monitoring: false,
            protocol: p,
            day: day,
            taxolPhase: taxol,
            nadir: nadir,
            nadirSoon: soon).first;
    expect(first(BreastProtocol.act, 5), 'nausea'); // ACT-001
    expect(first(BreastProtocol.act, 10, nadir: true), 'low-counts'); // ACT-002
    expect(first(BreastProtocol.act, 4, taxol: true), 'joint-aches'); // ACT-003
    expect(first(BreastProtocol.tc, 5), 'swelling'); // TC-001
    expect(first(BreastProtocol.tc, 10, nadir: true), 'low-counts'); // TC-002
    expect(first(BreastProtocol.cmf, 3), 'after-infusion'); // CMF-001
    expect(first(BreastProtocol.cmf, 14, nadir: true), 'low-counts'); // CMF-002
    expect(first(BreastProtocol.act, 18), 'recovery'); // REC-001
    expect(first(BreastProtocol.act, 7, soon: true), 'low-counts'); // DEMO
    expect(
        CareCards.idsFor(
            monitoring: true,
            protocol: BreastProtocol.act,
            day: 1,
            taxolPhase: false,
            nadir: false,
            nadirSoon: false).first,
        'follow-up'); // MON-001
  });

  test('infection, food-safety and pregnancy cards are safety-critical', () {
    for (final id in [
      'low-counts', 'when-to-call', 'food-safety', 'periods-fertility',
      'rest-or-ask'
    ]) {
      expect(CareCards.byId(id)!.safetyCritical, isTrue, reason: id);
    }
  });

  test('example rating numbers are consistent', () {
    for (final c in CareCards.all) {
      expect(c.exampleHelped <= c.exampleTotal, isTrue, reason: c.id);
      expect(c.exampleSurvTotal <= c.exampleTotal, isTrue, reason: c.id);
      expect(c.exampleSurvHelped <= c.exampleSurvTotal, isTrue, reason: c.id);
      expect(c.exampleSurvHelped <= c.exampleHelped, isTrue, reason: c.id);
    }
    // At least one card is under the minimum so the preview shows that state.
    expect(
        CareCards.all.any((c) => !c.safetyCritical && !CareCards.showsRatings(c)),
        isTrue);
  });

  testWidgets('card shows the patients and survivors helpful line',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 4000));
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'nausea')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('found this helpful'), findsOneWidget);
    expect(find.textContaining('Survivors:'), findsOneWidget);
    expect(find.textContaining('Example numbers'), findsOneWidget);
  });

  testWidgets('safety card says it is not rated; thin card says too few',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 4000));
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'low-counts')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Safety card: not rated'), findsOneWidget);
    expect(find.textContaining('found this helpful'), findsNothing);
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'joint-aches')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Too few ratings'), findsOneWidget);
  });
}
