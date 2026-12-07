import 'package:intl/intl.dart';

import '../../data/demo_reports.dart';
import '../utils/models.dart';
import '../utils/protocols.dart';
import '../utils/user_session.dart';

/// Builds the pre-visit report from what the patient actually entered:
/// her check-ins, and the blood tests entered by the care team or by her.
///
/// No AI. The rules are fixed and written down here so the clinical advisor
/// can read and change them. They are DRAFT until she signs.
///
///   HIGH      latest score 9 or more, or a rise of 2 points or more over the
///             last 7 days with a latest score of 5 or more
///   MODERATE  latest score 5 or more
///   STABLE    anything else (not listed)
///
/// The report shows what changed and what may be worth asking about. It never
/// diagnoses, never says what a blood value means, and never says what to do.
class ReportBuilder {
  static const _days = 14;

  static const _chemoSymptoms = <ProtocolSymptom>[
    SymptomLibrary.nausea, SymptomLibrary.vomiting, SymptomLibrary.fatigue,
    SymptomLibrary.fever, SymptomLibrary.pain, SymptomLibrary.mouthSores,
    SymptomLibrary.appetite, SymptomLibrary.constipation,
    SymptomLibrary.diarrhea, SymptomLibrary.neuropathy,
    SymptomLibrary.jointPain, SymptomLibrary.swelling,
    SymptomLibrary.skinNails, SymptomLibrary.breathlessness,
    SymptomLibrary.mood, SymptomLibrary.sleep, SymptomLibrary.infection,
    SymptomLibrary.heartPalpitations, SymptomLibrary.anxiety,
  ];

  static ProtocolSymptom _symptom(String key) {
    for (final s in _chemoSymptoms) {
      if (s.key == key) return s;
    }
    return ProtocolSymptom(
        key: key, label: key, arabicLabel: key, emoji: '');
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  static DemoReport build(UserSession s, {DateTime? now}) {
    now ??= DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: _days - 1));

    // One record per day, oldest first.
    final byDay = <int, CheckInRecord>{};
    for (final r in s.history) {
      final day = DateTime(r.date.year, r.date.month, r.date.day);
      final idx = day.difference(start).inDays;
      if (idx >= 0 && idx < _days) byDay[idx] = r;
    }

    // Series per symptom: 0 to 10, -1 when she did not check in that day.
    final keys = <String>{};
    for (final r in byDay.values) {
      keys.addAll(r.symptomScores.keys);
    }
    final series = <String, List<int>>{};
    for (final k in keys) {
      series[k] = [
        for (var i = 0; i < _days; i++)
          byDay[i] == null || !byDay[i]!.symptomScores.containsKey(k)
              ? -1
              : byDay[i]!.symptomScores[k]!.round().clamp(0, 10),
      ];
    }

    // Evaluate each symptom with the draft rules.
    final eval = <_Eval>[];
    for (final e in series.entries) {
      final vals = e.value;
      final seen = vals.where((v) => v >= 0).toList();
      if (seen.isEmpty) continue;
      final latest = seen.last;
      final week = vals.sublist(_days - 7).where((v) => v >= 0).toList();
      final earliestWeek = week.isEmpty ? latest : week.first;
      final rise = latest - earliestWeek;
      final peak = seen.reduce((a, b) => a > b ? a : b);
      final level = (latest >= 9 || (rise >= 2 && latest >= 5))
          ? 'HIGH'
          : latest >= 5
              ? 'MODERATE'
              : 'STABLE';
      // Days she said it stopped normal activities, among the last 4 check-ins.
      var asked = 0, stopped = 0;
      final recent = byDay.keys.toList()..sort();
      for (final i in recent.reversed.take(4)) {
        final a = byDay[i]!.interferenceAnswers[e.key];
        if (a != null) {
          asked++;
          if (a) stopped++;
        }
      }
      eval.add(_Eval(e.key, vals, latest, earliestWeek, rise, peak, level,
          asked, stopped));
    }
    int rank(String l) => l == 'HIGH' ? 0 : l == 'MODERATE' ? 1 : 2;
    eval.sort((a, b) {
      final c = rank(a.level).compareTo(rank(b.level));
      return c != 0 ? c : b.peak.compareTo(a.peak);
    });

    final shown = eval.where((e) => e.peak >= 2).take(5).toList();
    final trends = [
      for (final e in shown)
        DemoTrend(
          symptom: _symptom(e.key).label,
          symptomArabic: _symptom(e.key).arabicLabel,
          values: e.values,
          note: e.rise >= 2
              ? 'Up from ${e.earliestWeek} to ${e.latest}'
              : e.rise <= -2
                  ? 'Down from ${e.earliestWeek} to ${e.latest}'
                  : 'Steady at ${e.latest}',
        ),
    ];

    final flagged = eval.where((e) => e.level != 'STABLE').toList();
    final alerts = <DemoAlert>[
      for (final e in flagged)
        DemoAlert(
          symptom: _symptom(e.key).label,
          level: e.level,
          detail:
              '${e.latest} of 10 on the last check-in'
              '${e.rise >= 2 ? ', up from ${e.earliestWeek} a week ago' : ''}.'
              '${e.asked > 0 && e.stopped > 0 ? " She said it stopped daily tasks on ${e.stopped} of the last ${e.asked} days she answered." : ""}'
              ' Draft rule: ${e.level == "HIGH" && e.rise >= 2 ? "a rise of 2 points or more in 7 days" : "a score of 5 or more"}.',
        ),
    ];
    final fever = eval.where((e) => e.key == 'fever').toList();
    if (fever.isNotEmpty && fever.first.peak == 0) {
      alerts.add(const DemoAlert(
        symptom: 'Fever and infection signs',
        level: 'STABLE',
        detail: 'No fever or chills reported in 14 days.',
      ));
    }

    // Blood tests from the most recent panels, as entered.
    final df = DateFormat('d MMM yyyy');
    final labs = <DemoLab>[];
    for (final l in s.labs.take(2)) {
      for (final m in l.metrics) {
        labs.add(DemoLab(
          testName: m.name,
          uploadDate:
              '${df.format(l.date)} · ${l.byPatient ? "added by the patient" : "from the care team"}',
          value: '${_num(m.value)} ${m.unit}'.trim(),
          normalRange: '${_num(m.normalMin)}–${_num(m.normalMax)}',
          status: m.isLow ? 'LOW' : m.isHigh ? 'HIGH' : 'NORMAL',
          previous: m.previousValue != null
              ? 'Previous ${_num(m.previousValue!)} ${m.unit}'.trim()
              : 'First result',
        ));
      }
    }

    final done = byDay.length;
    final summary = StringBuffer();
    final summaryAr = StringBuffer();
    if (done == 0) {
      summary.write(
          'No check-ins in the last 14 days yet. This report fills in as she checks in.');
      summaryAr.write(
          'لا توجد متابعات خلال آخر 14 يوماً بعد. يمتلئ هذا التقرير كلما سجّلت المتابعة.');
    } else {
      summary.write('What changed in 14 days: ');
      summaryAr.write('ما تغيّر خلال 14 يوماً: ');
      if (shown.isEmpty) {
        summary.write('no symptom reached 2 out of 10.');
        summaryAr.write('لم يصل أي عرَض إلى 2 من 10.');
      } else {
        for (final e in shown) {
          final sy = _symptom(e.key);
          summary.write(
              '${sy.label.toLowerCase()} ${e.rise >= 2 ? "rose" : e.rise <= -2 ? "eased" : "is steady"}'
              ' (${e.earliestWeek} to ${e.latest} out of 10). ');
          summaryAr.write(
              '${sy.arabicLabel}: من ${e.earliestWeek} إلى ${e.latest} من 10. ');
        }
      }
    }

    final points = <DemoTalkingPoint>[];
    String? quote;
    for (final i in (byDay.keys.toList()..sort()).reversed) {
      final n = byDay[i]!.note.trim();
      if (n.isNotEmpty) {
        quote = n;
        break;
      }
    }
    for (final e in flagged.take(2)) {
      final sy = _symptom(e.key);
      final withQuote = quote != null && points.isEmpty;
      points.add(DemoTalkingPoint(
        english:
            '${sy.label} ${e.rise >= 2 ? "rose from ${e.earliestWeek} to ${e.latest}" : "is at ${e.latest}"} out of 10.'
            '${e.stopped > 0 ? " She said it stopped daily tasks on ${e.stopped} of the last ${e.asked} days she answered." : ""}'
            '${withQuote ? " In her words: \"$quote\"" : ""}',
        arabic:
            '${sy.arabicLabel}: ${e.rise >= 2 ? "من ${e.earliestWeek} إلى ${e.latest}" : "${e.latest}"} من 10.'
            '${withQuote ? " بكلماتها: «$quote»" : ""}',
        checklistItem:
            'Ask about: ${sy.label.toLowerCase()}${e.stopped > 0 ? " and how it affects daily tasks" : ""}',
        flagLevel: e.level,
        patientWordsUsed: withQuote,
      ));
    }
    final outOfRange = labs.where((l) => l.status != 'NORMAL').toList();
    if (outOfRange.isNotEmpty && points.length < 3) {
      points.add(DemoTalkingPoint(
        english:
            '${outOfRange.length} blood value${outOfRange.length == 1 ? " is" : "s are"} outside the lab range: '
            '${outOfRange.map((l) => "${l.testName} ${l.status == "LOW" ? "below" : "above"} it (${l.value})").join(", ")}. '
            'Rehlah shows the values only. It does not interpret them.',
        arabic:
            '${outOfRange.length} من قيم الدم خارج نطاق المختبر: ${outOfRange.map((l) => "${l.testName} (${l.value})").join("، ")}. تعرض رحلة القيم فقط ولا تفسّرها.',
        checklistItem: 'Ask about: whether any repeat blood tests are planned',
        flagLevel: 'MODERATE',
        patientWordsUsed: false,
      ));
    }
    if (points.isEmpty) {
      points.add(const DemoTalkingPoint(
        english:
            'No symptom reached a draft flag in the last 14 days. Nothing stands out from the check-ins.',
        arabic:
            'لم يصل أي عرَض إلى تنبيه مسودة خلال آخر 14 يوماً. لا شيء لافت في المتابعات.',
        checklistItem: 'Ask about: anything she wants to raise',
        flagLevel: 'STABLE',
        patientWordsUsed: false,
      ));
    }

    final up = s.upcomingAppointments;
    final phase = s.currentPhase;
    return DemoReport(
      code: 'LIVE',
      patientName: s.name,
      diagnosis: s.cancerType,
      protocol: s.protocol.name,
      cycleLabel: s.totalCycles > 0
          ? 'Cycle ${s.currentCycle} of ${s.totalCycles}'
          : 'Before treatment',
      phaseEnglish: s.totalCycles > 0 ? phase.name : s.treatmentPhase,
      phaseArabic: '',
      daysSinceInfusion: s.dayInCycle,
      nadirActive: s.isNadirWindow,
      nadirWindow: 'Days ${phase.cycleDay}–${phase.cycleDayEnd}',
      checkinsCompleted: done,
      checkinsTotalDays: _days,
      appointmentLabel: up.isEmpty
          ? 'No visit booked'
          : '${up.first.title} · ${DateFormat('EEE d MMM').format(up.first.dateTime)}',
      protocolContext:
          '${s.protocol.name}, ${s.totalCycles > 0 ? "cycle ${s.currentCycle} of ${s.totalCycles}, day ${s.dayInCycle}" : s.treatmentPhase}. She checked in on $done of the last $_days days.',
      protocolContextArabic:
          'بروتوكول ${s.protocol.name}${s.totalCycles > 0 ? "، الدورة ${s.currentCycle} من ${s.totalCycles}، اليوم ${s.dayInCycle}" : ""}. سجّلت المتابعة في $done يوماً من آخر $_days يوماً.',
      symptomSummary: summary.toString().trim(),
      symptomSummaryArabic: summaryAr.toString().trim(),
      alerts: alerts,
      medications: const [],
      labs: labs,
      talkingPoints: points,
      trends: trends,
      isExample: false,
      gaps: [
        'Medicine doses by day are not recorded yet, so adherence is not shown.',
        'The reason for a missed dose is not recorded yet.',
        if (labs.isEmpty) 'No blood test results have been entered.',
      ],
    );
  }
}

class _Eval {
  final String key;
  final List<int> values;
  final int latest, earliestWeek, rise, peak, asked, stopped;
  final String level;
  const _Eval(this.key, this.values, this.latest, this.earliestWeek, this.rise,
      this.peak, this.level, this.asked, this.stopped);
}
