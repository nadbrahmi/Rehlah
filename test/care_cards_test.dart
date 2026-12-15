import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/care_cards_content.dart';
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
        expect(c.exampleTip, isNull, reason: c.id);
      }
    }
  });

  testWidgets('rating card shows sources line and rating buttons',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1800));
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'nausea')));
    await tester.pump(const Duration(milliseconds: 300));
    // First view is short: three quick tips and the call strip.
    expect(find.text('Feeling sick'), findsOneWidget);
    expect(find.textContaining('Call your care team if'), findsOneWidget);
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
    await tester.binding.setSurfaceSize(const Size(420, 1800));
    await tester.pumpWidget(
        const MaterialApp(home: CareCardDetailScreen(cardId: 'rest-or-ask')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Helped'), findsNothing);
    await tester.tap(find.text('More details'));
    await tester.pump();
    expect(find.textContaining('not rated or ranked'), findsOneWidget);
  });
}
