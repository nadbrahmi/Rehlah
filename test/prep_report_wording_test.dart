import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/data/demo_reports.dart';

void main() {
  // Locked MVP: the report never diagnoses, never says what a value means,
  // and never tells the oncologist what to do.
  final banned = RegExp(
      r'\b(anaemia|anemia|toxicity|safe for|warranted|consider|should|'
      r'recommend|diagnos|dose modification|intervention|consistent with|'
      r'exceeded|required|likely|monitor)\b',
      caseSensitive: false);

  test('example reports use neutral wording', () {
    for (final r in demoReports) {
      final texts = <String>[
        r.protocolContext, r.symptomSummary,
        for (final a in r.alerts) a.detail,
        for (final l in r.labs) l.previous,
        for (final t in r.talkingPoints) ...[t.english, t.checklistItem],
      ];
      for (final t in texts) {
        expect(banned.hasMatch(t), isFalse, reason: '${r.code}: $t');
      }
    }
  });

  test('every talking point is a question to ask, with Arabic', () {
    for (final r in demoReports) {
      for (final t in r.talkingPoints) {
        expect(t.checklistItem.startsWith('Ask about:'), isTrue,
            reason: t.checklistItem);
        expect(t.arabic.trim().isNotEmpty, isTrue);
      }
      for (final tr in r.trends) {
        expect(tr.values.length, 14, reason: '${r.code} ${tr.symptom}');
      }
    }
  });

  test('every example report has a lab range and a previous value', () {
    for (final r in demoReports) {
      expect(r.labs.isNotEmpty, isTrue);
      for (final l in r.labs) {
        expect(l.normalRange.isNotEmpty && l.previous.isNotEmpty, isTrue);
      }
    }
  });
}
