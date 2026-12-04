import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/surgery_guide_content.dart';
import 'package:rehlah/core/content/what_to_expect_content.dart'
    show ContentStatus;

List<String> _allText(SurgeryGuidePack p) => [
      ...p.intro,
      for (final o in p.options) ...[
        o.title,
        o.summary,
        ...o.goodToKnow,
        ...o.thinkAbout,
      ],
      p.timingTitle,
      ...p.timing,
      ...p.askSurgeon,
      ...p.bringToVisit,
      ...p.whenToCall,
    ];

void main() {
  const pack = SurgeryGuideContent.pack;

  group('Surgery guide content', () {
    test('has the main options, including no reconstruction', () {
      final ids = pack.options.map((o) => o.id).toList();
      expect(ids, containsAll(['implant', 'diep', 'none']));
    });

    test('every option shows good things and things to think about', () {
      for (final o in pack.options) {
        expect(o.goodToKnow, isNotEmpty, reason: o.id);
        expect(o.thinkAbout, isNotEmpty, reason: o.id);
        expect(o.summary.trim(), isNotEmpty, reason: o.id);
      }
    });

    test('has questions to ask the surgeon and sources', () {
      expect(pack.askSurgeon.length, greaterThanOrEqualTo(8));
      expect(pack.sources, isNotEmpty);
    });

    test('names trusted public sources from several countries', () {
      final all = pack.sources.join(' | ');
      for (final org in ['HAS', 'Ligue contre le cancer', 'Deutsche Krebsgesellschaft',
          'Macmillan', 'Cancer Research UK']) {
        expect(all.contains(org), isTrue, reason: org);
      }
    });

    test('hospital numbers and figures are confirmed by the surgeon', () {
      expect(pack.whenToCall, isNotEmpty);
      expect(pack.whenToCall.any((t) => t.contains('38')), isTrue);
      expect(pack.whenToCall.any((t) => t.contains('[Hospital')), isTrue);
    });

    test('never ranks or tells the patient what to choose', () {
      final banned = RegExp(
        r'\b(best|better|worse|should choose|you should|we recommend|recommended|normal)\b',
        caseSensitive: false,
      );
      for (final t in _allText(pack)) {
        expect(banned.hasMatch(t), isFalse, reason: t);
      }
    });

    test('an approved pack has no unconfirmed [bracketed] items', () {
      if (pack.status == ContentStatus.approved) {
        for (final t in _allText(pack)) {
          expect(t.contains('['), isFalse, reason: t);
        }
      }
    });
  });
}
