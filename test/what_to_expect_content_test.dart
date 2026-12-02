import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/what_to_expect_content.dart';
import 'package:rehlah/core/utils/protocols.dart';

void main() {
  group('What to expect content packs', () {
    for (final pack in WhatToExpectContent.packs) {
      group(pack.id, () {
        test('every cycle day has exactly one card', () {
          for (var day = 1; day <= pack.cycleLength; day++) {
            final matches = pack.cards.where((c) => c.covers(day)).length;
            expect(matches, 1, reason: '${pack.id} day $day');
          }
        });

        test('cards do not run past the cycle', () {
          for (final c in pack.cards) {
            expect(c.dayStart >= 1, isTrue, reason: c.title);
            expect(c.dayEnd <= pack.cycleLength, isTrue, reason: c.title);
            expect(c.dayStart <= c.dayEnd, isTrue, reason: c.title);
          }
        });

        test('every card says when to call the care team', () {
          for (final c in pack.cards) {
            expect(c.callIf, isNotEmpty, reason: c.title);
            expect(c.commonNow, isNotEmpty, reason: c.title);
          }
        });

        test('never says a symptom is "normal"', () {
          final all = [
            for (final c in pack.cards) ...c.commonNow,
            for (final c in pack.cards) ...c.whatHelps,
            for (final c in pack.cards) ...c.callIf,
            ...pack.cycleNotes.values,
          ];
          for (final t in all) {
            expect(t.toLowerCase().contains('normal'), isFalse, reason: t);
          }
        });

        test('approved packs have no unconfirmed [bracket] items', () {
          if (pack.status != ContentStatus.approved) return;
          final all = [
            for (final c in pack.cards) ...c.commonNow,
            for (final c in pack.cards) ...c.whatHelps,
            for (final c in pack.cards) ...c.callIf,
            ...pack.cycleNotes.values,
          ];
          for (final t in all) {
            expect(t.contains('['), isFalse, reason: t);
          }
        });
      });
    }

    test('cycle length matches the protocol', () {
      expect(WhatToExpectContent.packFor(BreastProtocol.tc)!.cycleLength, 21);
      expect(WhatToExpectContent.packFor(BreastProtocol.cmf)!.cycleLength, 28);
      expect(
          WhatToExpectContent.packFor(BreastProtocol.act, isTaxolPhase: false)!
              .cycleLength,
          21);
    });

    test('no pack for the Taxol block yet', () {
      expect(
          WhatToExpectContent.packFor(BreastProtocol.act, isTaxolPhase: true),
          isNull);
    });
  });
}
