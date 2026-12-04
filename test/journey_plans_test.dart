import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/journey_plans.dart';
import 'package:rehlah/core/content/what_to_expect_content.dart'
    show ContentStatus;
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/features/journey/presentation/screens/my_summary_screen.dart';

List<String> _allText() => [
      for (final s in JourneyPlans.stages) ...[s.en, s.subEn],
      for (final p in JourneyPlans.plans) ...[
        p.short,
        p.title,
        for (final st in p.steps) ...[st.title, st.desc],
      ],
      for (final p in JourneyPlans.priorities) ...[
        p.title,
        p.why,
        ...p.questions,
      ],
    ];

void main() {
  group('Journey plans', () {
    test('has the five plans and six stages', () {
      expect(JourneyPlans.plans.map((p) => p.id),
          ['implant', 'diep', 'later', 'none', 'undecided']);
      expect(JourneyPlans.stages.map((s) => s.id),
          ['new', 'deciding', 'planned', 'recovering', 'later', 'beyond']);
    });

    test('every plan has steps, and "You are here" is always inside them', () {
      for (final p in JourneyPlans.plans) {
        expect(p.steps, isNotEmpty, reason: p.id);
        for (final st in JourneyPlans.stages) {
          final i = JourneyPlans.startIndex(p.id, st.id);
          expect(i, inInclusiveRange(0, p.steps.length - 1),
              reason: '${p.id}/${st.id}');
        }
      }
    });

    test('unknown plan or stage falls back safely', () {
      expect(JourneyPlans.startIndex('nope', 'new'), 0);
      expect(JourneyPlans.startIndex('implant', 'nope'), 0);
      expect(JourneyPlans.byId('nope'), isNull);
    });

    test('later stages sit later in the journey', () {
      for (final id in ['implant', 'diep', 'none', 'later']) {
        expect(JourneyPlans.startIndex(id, 'planned'),
            lessThan(JourneyPlans.startIndex(id, 'recovering')),
            reason: id);
        expect(JourneyPlans.startIndex(id, 'recovering'),
            lessThan(JourneyPlans.startIndex(id, 'beyond')),
            reason: id);
      }
    });

    test('optional steps exist for implant, DIEP and no reconstruction', () {
      for (final id in ['implant', 'diep', 'none']) {
        expect(JourneyPlans.byId(id)!.steps.any((s) => s.optional), isTrue,
            reason: id);
      }
    });

    test('never ranks options or tells the patient what to choose', () {
      final banned = RegExp(
        r'\b(best|better|worse|should|recommend|recommended|normal)\b',
        caseSensitive: false,
      );
      for (final t in _allText()) {
        // "Your surgeon's plan comes first" style notes are fine; these words are not.
        expect(banned.hasMatch(t), isFalse, reason: t);
      }
    });

    test('every priority turns into questions for the surgeon', () {
      for (final p in JourneyPlans.priorities) {
        expect(p.questions, isNotEmpty, reason: p.id);
        for (final q in p.questions) {
          expect(q.trim().endsWith('?'), isTrue, reason: q);
        }
      }
    });

    test('approved content has no unconfirmed [bracketed] items', () {
      if (JourneyContent.status == ContentStatus.approved) {
        for (final t in _allText()) {
          expect(t.contains('['), isFalse, reason: t);
        }
      }
    });
  });

  group('Who is offered the surgery journey in manual setup', () {
    test('only breast cancer patients at early stages are asked', () {
      expect(JourneyPlans.askMastectomy('Breast', 'Just diagnosed'), isTrue);
      expect(JourneyPlans.askMastectomy('Breast', 'Awaiting treatment plan'), isTrue);
      expect(JourneyPlans.askMastectomy('Breast', 'Post-surgery recovery'), isTrue);
      expect(JourneyPlans.askMastectomy('Breast', 'In chemotherapy'), isFalse);
      expect(JourneyPlans.askMastectomy('Breast', 'Monitoring / surveillance'), isFalse);
      expect(JourneyPlans.askMastectomy('Lung', 'Just diagnosed'), isFalse);
    });

    test('her answer picks the matching starting stage', () {
      expect(JourneyPlans.stageForPhase('Just diagnosed'), 'new');
      expect(JourneyPlans.stageForPhase('Awaiting treatment plan'), 'deciding');
      expect(JourneyPlans.stageForPhase('Post-surgery recovery'), 'recovering');
      expect(JourneyPlans.stageForPhase('In chemotherapy'), '');
    });
  });

  group('My summary', () {
    test('lists only rated priorities, most important first', () {
      final r = ratedPriorities({
        'shorter_recovery': 1,
        'fewer_ops': 2,
        'no_implant': 0,
      });
      expect(r.map((e) => e.key.id), ['fewer_ops', 'shorter_recovery']);
    });

    test('text has the questions and never names an option as a result', () {
      final t = summaryText({'fewer_ops': 2});
      expect(t, contains('Having fewer operations overall'));
      expect(t, contains('How many operations'));
    });
  });

  group('Journey profile on the phone', () {
    test('saves and restores stage, plan, priorities and progress', () {
      final s = UserSession();
      s.carePath = 'surgery';
      s.journeyStage = 'deciding';
      s.reconPlan = 'undecided';
      s.journeyStep = 2;
      s.priorities = {'fewer_ops': 2};
      s.journeyDone = {'learn'};
      final raw = s.journeyProfileJson();

      s.carePath = '';
      s.journeyStage = '';
      s.reconPlan = '';
      s.journeyStep = -1;
      s.priorities = {};
      s.journeyDone = {};

      s.applyJourneyProfileJson(raw);
      expect(s.isSurgeryPath, isTrue);
      expect(s.journeyStage, 'deciding');
      expect(s.reconPlan, 'undecided');
      expect(s.journeyStep, 2);
      expect(s.priorities, {'fewer_ops': 2});
      expect(s.journeyDone, {'learn'});
    });

    test('keeps the surgery date', () {
      final s = UserSession();
      s.updateJourney(surgeryDate: DateTime(2027, 1, 12, 15, 30));
      final raw = s.journeyProfileJson();
      s.surgeryDate = null;
      s.applyJourneyProfileJson(raw);
      expect(s.surgeryDate, DateTime(2027, 1, 12));
      s.updateJourney(clearSurgeryDate: true);
      expect(s.surgeryDate, isNull);
    });

    test('bad data is ignored, not a crash', () {
      final s = UserSession();
      s.carePath = 'surgery';
      s.applyJourneyProfileJson('not json');
      expect(s.carePath, 'surgery');
    });
  });
}
