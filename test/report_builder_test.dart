import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/services/report_builder.dart';
import 'package:rehlah/core/utils/models.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final banned = RegExp(
      r'\b(anaemia|anemia|toxicity|safe for|warranted|consider|should|'
      r'recommend|diagnos|dose modification|intervention|consistent with|'
      r'exceeded|required|likely|monitor)\b',
      caseSensitive: false);

  test('report is built from real check-ins and care-team blood tests', () {
    final now = DateTime(2026, 12, 7, 12);
    final s = UserSession();
    s.name = 'Test';
    // Newest first, as the server returns them.
    final rows = <Map<String, dynamic>>[
      for (var i = 0; i < 14; i++)
        {
          'created_at': now.subtract(Duration(days: i)).toIso8601String(),
          'mood_score': 2,
          'symptom_scores': {
            'neuropathy': i < 4 ? 7.0 : 2.0,
            'fever': 0.0,
            'fatigue': 2.0,
          },
          'notes': i == 0 ? 'My fingers are numb every morning' : '',
        }
    ];
    s.initCheckInHistoryTyped(rows);
    s.addLabResult(LabResult(
      id: 'l1', panelName: 'CBC', date: DateTime(2026, 12, 5),
      metrics: const [
        LabMetric(name: 'Hemoglobin', value: 10.8, unit: 'g/dL',
            normalMin: 12, normalMax: 15.5, previousValue: 11.6),
        LabMetric(name: 'Platelets', value: 210, unit: 'x10^9/L',
            normalMin: 150, normalMax: 400),
      ],
    ));

    final r = ReportBuilder.build(s, now: now);
    expect(r.isExample, isFalse);
    expect(r.checkinsCompleted, 14);

    final numb = r.trends.firstWhere((t) => t.symptom == 'Tingling / numbness');
    expect(numb.values.length, 14);
    expect(numb.values.last, 7);
    expect(r.alerts.first.level, 'HIGH');
    expect(r.alerts.any((a) => a.symptom.contains('Fever') && a.level == 'STABLE'),
        isTrue);

    final hb = r.labs.firstWhere((l) => l.testName == 'Hemoglobin');
    expect(hb.status, 'LOW');
    expect(hb.previous, contains('11.6'));

    expect(r.talkingPoints.length, lessThanOrEqualTo(3));
    expect(r.talkingPoints.first.patientWordsUsed, isTrue);
    for (final t in r.talkingPoints) {
      expect(t.checklistItem.startsWith('Ask about:'), isTrue);
      expect(banned.hasMatch(t.english), isFalse, reason: t.english);
      expect(banned.hasMatch(t.checklistItem), isFalse);
    }
    expect(r.gaps, isNotEmpty);
  });

  test('a patient with no check-ins gets an honest empty report', () {
    final s = UserSession();
    s.removeLabResult('l1');
    s.initCheckInHistoryTyped(const []);
    final r = ReportBuilder.build(s, now: DateTime(2026, 12, 7));
    expect(r.checkinsCompleted, 0);
    expect(r.symptomSummary, contains('No check-ins'));
    expect(r.talkingPoints.single.flagLevel, 'STABLE');
  });
}
