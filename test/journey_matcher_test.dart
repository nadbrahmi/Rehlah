import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/journey_matcher.dart';
import 'package:rehlah/core/content/journey_plans.dart';

JourneyMatch m(Set<String> c, [String t = '', String phase = 'Just diagnosed']) =>
    JourneyMatcher.match(chosen: c, text: t, phase: phase);

void main() {
  group('JourneyMatcher', () {
    test('"None of these" adds nothing', () {
      expect(m({'none'}).surgery, isFalse);
    });

    test('waiting for results only adds nothing', () {
      expect(m({'waiting'}).surgery, isFalse);
    });

    test('nothing chosen and no words adds nothing', () {
      expect(m({}).surgery, isFalse);
    });

    test('mastectomy option leads to the new stage and undecided plan', () {
      final r = m({'mastectomy'});
      expect(r.surgery, isTrue);
      expect(r.stage, 'new');
      expect(r.plan, 'undecided');
    });

    test('thinking about reconstruction leads to deciding', () {
      final r = m({'mastectomy', 'recon_thinking'});
      expect(r.stage, 'deciding');
      expect(r.plan, 'undecided');
    });

    test('free text: mastectomy and reconstruction not decided', () {
      final r = m({}, 'My doctor mentioned a mastectomy and I am not sure about reconstruction.');
      expect(r.surgery, isTrue);
      expect(r.stage, 'deciding');
      expect(r.plan, 'undecided');
    });

    test('free text names a plan', () {
      expect(m({}, 'I will have a mastectomy with an implant').plan, 'implant');
      expect(m({}, 'mastectomy and DIEP flap').plan, 'diep');
      expect(m({}, 'mastectomy, no reconstruction').plan, 'none');
      expect(m({}, 'mastectomy, reconstruction later').plan, 'later');
    });

    test('already had surgery leads to recovering', () {
      expect(m({'had_surgery'}, '', 'Post-surgery recovery').stage, 'recovering');
      expect(m({}, 'I had a mastectomy last month').stage, 'recovering');
    });

    test('Arabic words are understood', () {
      expect(m({}, 'قال الطبيب إنني قد أحتاج استئصال الثدي').surgery, isTrue);
    });

    test('every result points to a real stage and plan', () {
      final samples = [
        m({'mastectomy'}),
        m({'surgery_maybe'}),
        m({'had_surgery', 'recon_thinking'}, '', 'Post-surgery recovery'),
        m({}, 'implant later'),
      ];
      for (final r in samples.where((r) => r.surgery)) {
        expect(JourneyPlans.stageById(r.stage), isNotNull, reason: r.stage);
        expect(JourneyPlans.byId(r.plan), isNotNull, reason: r.plan);
        expect(r.chipsEn, isNotEmpty);
        expect(r.chipsAr.length, r.chipsEn.length);
      }
    });

    test('options use neutral wording', () {
      for (final o in JourneyMatcher.options) {
        for (final bad in ['best', 'should', 'recommend', 'normal']) {
          expect(o.en.toLowerCase().contains(bad), isFalse, reason: o.en);
        }
      }
    });
  });
}
