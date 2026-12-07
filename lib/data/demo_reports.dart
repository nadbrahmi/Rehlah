class DemoAlert {
  final String symptom;
  final String detail;
  final String level; // HIGH / MODERATE / STABLE

  const DemoAlert({
    required this.symptom,
    required this.detail,
    required this.level,
  });
}

class DemoMedication {
  final String name;
  final int takenDays;
  final int totalDays;
  final List<String> missedDates;
  final String missedReason;
  final String? refillAlert;

  const DemoMedication({
    required this.name,
    required this.takenDays,
    required this.totalDays,
    required this.missedDates,
    required this.missedReason,
    this.refillAlert,
  });
}

/// One blood test value, as entered by the care team. The report shows the
/// value, the hospital lab's own range and the previous value. It never says
/// what a value means.
class DemoLab {
  final String testName;
  final String uploadDate; // date of the blood test
  final String value;
  final String normalRange; // the lab's own range
  final String status; // LOW / NORMAL / HIGH relative to that range
  final String previous; // previous value, e.g. "Previous 38 U/L (14 Nov)"

  const DemoLab({
    required this.testName,
    required this.uploadDate,
    required this.value,
    required this.normalRange,
    required this.status,
    required this.previous,
  });
}

/// The patient's own scores over the last 14 days, oldest first, on the
/// 0 to 10 scale. A value of -1 means no check-in that day.
class DemoTrend {
  final String symptom;
  final String symptomArabic;
  final List<int> values;
  final String note;

  const DemoTrend({
    required this.symptom,
    required this.symptomArabic,
    required this.values,
    this.note = '',
  });
}

class DemoTalkingPoint {
  final String english;
  final String arabic;
  final String checklistItem;
  final String flagLevel; // HIGH / MODERATE / STABLE
  final bool patientWordsUsed;

  const DemoTalkingPoint({
    required this.english,
    required this.arabic,
    required this.checklistItem,
    required this.flagLevel,
    required this.patientWordsUsed,
  });
}

class DemoReport {
  final String code;
  final String patientName;
  final String diagnosis;
  final String protocol;
  final String cycleLabel;
  final String phaseEnglish;
  final String phaseArabic;
  final int daysSinceInfusion;
  final bool nadirActive;
  final String nadirWindow;
  final int checkinsCompleted;
  final int checkinsTotalDays;
  final String appointmentLabel;
  // Section 1 — Protocol Adherence Context
  final String protocolContext;
  final String protocolContextArabic;
  // Section 2 — Phase-Specific Symptom Summary
  final String symptomSummary;
  final String symptomSummaryArabic;
  // Section 3 — Threshold Alerts
  final List<DemoAlert> alerts;
  // Section 4 — Medication Adherence
  final List<DemoMedication> medications;
  // Section 5 — Lab Correlation
  final List<DemoLab> labs;
  // Section 6 — Talking Points
  final List<DemoTalkingPoint> talkingPoints;
  // Patient-reported scores, last 14 days
  final List<DemoTrend> trends;
  /// true for the fictional example patients; false when built from real data.
  final bool isExample;
  /// Things the report cannot show yet, said plainly.
  final List<String> gaps;

  const DemoReport({
    required this.code,
    required this.patientName,
    required this.diagnosis,
    required this.protocol,
    required this.cycleLabel,
    required this.phaseEnglish,
    required this.phaseArabic,
    required this.daysSinceInfusion,
    required this.nadirActive,
    required this.nadirWindow,
    required this.checkinsCompleted,
    required this.checkinsTotalDays,
    required this.appointmentLabel,
    required this.protocolContext,
    required this.protocolContextArabic,
    required this.symptomSummary,
    required this.symptomSummaryArabic,
    required this.alerts,
    required this.medications,
    required this.labs,
    required this.talkingPoints,
    this.trends = const [],
    this.isExample = true,
    this.gaps = const [],
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Example reports. ALL PATIENTS AND VALUES ARE FICTIONAL.
//
// Wording rules (Locked MVP): the report shows what the patient reported, what
// changed, and what may be worth asking about. It never diagnoses, never says
// what a blood value means, and never tells the oncologist what to do.
// Thresholds below are DRAFT placeholders until the clinical advisor signs.
// Blood ranges are examples; real reports use the hospital lab's own ranges.
// ─────────────────────────────────────────────────────────────────────────────

const List<DemoReport> demoReports = [

  // ── Report 1 — REHLAH-ACT-003 · Nadia ──────────────────────────────────────
  DemoReport(
    code: 'REHLAH-ACT-003',
    patientName: 'Nadia',
    diagnosis: 'Breast cancer · Grade II · ER+/PR+ · HER2 negative',
    protocol: 'AC-T (paclitaxel phase)',
    cycleLabel: 'Cycle 7 of 8',
    phaseEnglish: 'Day 4 after infusion · pain window',
    phaseArabic: 'اليوم الرابع بعد الجلسة · فترة الألم',
    daysSinceInfusion: 4,
    nadirActive: false,
    nadirWindow: 'Days 6–14',
    checkinsCompleted: 13,
    checkinsTotalDays: 14,
    appointmentLabel: 'Consultation · in 2 days',
    protocolContext:
        'AC-T, paclitaxel phase: cycle 7 of 8, day 4 after infusion. The low blood count window (days 6 to 14) has not started. She checked in on 13 of the last 14 days.',
    protocolContextArabic:
        'بروتوكول AC-T، مرحلة باكليتاكسيل: الدورة 7 من 8، اليوم الرابع بعد الجلسة. لم تبدأ بعد فترة انخفاض الدم (من اليوم 6 إلى 14). سجّلت المتابعة في 13 يوماً من آخر 14 يوماً.',
    symptomSummary:
        'What changed in 14 days: numbness in the fingers rose from 2 to 7 out of 10 and did not return to 0 between cycles. Joint and muscle pain reached 7 out of 10 on days 3 and 4 after infusion. Fatigue is steady at 5 out of 10. No fever or chills reported. Mood is steady.',
    symptomSummaryArabic:
        'ما تغيّر خلال 14 يوماً: ارتفع التنميل في الأصابع من 2 إلى 7 من 10 ولم يعد إلى 0 بين الدورتين. بلغ ألم المفاصل والعضلات 7 من 10 في اليومين الثالث والرابع بعد الجلسة. الإرهاق ثابت عند 5 من 10. لم تُبلّغ عن حمّى أو قشعريرة. المزاج ثابت.',
    trends: [
      DemoTrend(
        symptom: 'Numbness in fingers',
        symptomArabic: 'تنميل الأصابع',
        values: [2, 2, 2, 2, 5, 5, 5, 5, 5, 5, 7, 7, 7, 7],
        note: 'Up from 2 to 7',
      ),
      DemoTrend(
        symptom: 'Joint and muscle pain',
        symptomArabic: 'ألم المفاصل والعضلات',
        values: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 5, 7, 7],
        note: 'Highest on days 3 and 4',
      ),
      DemoTrend(
        symptom: 'Fatigue',
        symptomArabic: 'الإرهاق',
        values: [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 5, 5, 5, 5],
        note: 'Steady at 5',
      ),
      DemoTrend(
        symptom: 'Mood',
        symptomArabic: 'المزاج',
        values: [2, 2, 2, -1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2],
        note: 'Steady',
      ),
    ],
    alerts: [
      DemoAlert(
        symptom: 'Numbness in fingers',
        level: 'HIGH',
        detail:
            '7 of 10 on the last 4 days, up from 2 of 10 ten days ago. She said it stopped daily tasks on 3 of the last 4 days. Draft rule met: a rise of 2 points or more in 7 days.',
      ),
      DemoAlert(
        symptom: 'Joint and muscle pain',
        level: 'MODERATE',
        detail:
            '7 of 10 on days 3 and 4 after infusion. She said it stopped daily tasks on 2 of 3 days she answered. Draft rule: a score of 5 or more.',
      ),
      DemoAlert(
        symptom: 'Fever and infection signs',
        level: 'STABLE',
        detail: 'No fever or chills reported in 14 days.',
      ),
    ],
    medications: [
      DemoMedication(
        name: 'Ondansetron 8 mg (days 1 to 3)',
        takenDays: 3,
        totalDays: 3,
        missedDates: [],
        missedReason: '',
      ),
      DemoMedication(
        name: 'Paracetamol 1 g (when needed)',
        takenDays: 2,
        totalDays: 4,
        missedDates: ['Day 3', 'Day 4'],
        missedReason: 'Forgot ×2',
      ),
    ],
    labs: [
      DemoLab(
        testName: 'Hemoglobin',
        uploadDate: 'Cycle 7, day 1',
        value: '10.8 g/dL',
        normalRange: '12.0–15.5',
        status: 'LOW',
        previous: 'Previous 11.6 g/dL (cycle 6, day 1)',
      ),
      DemoLab(
        testName: 'Neutrophils',
        uploadDate: 'Cycle 7, day 1',
        value: '2.9 ×10⁹/L',
        normalRange: '1.8–7.7',
        status: 'NORMAL',
        previous: 'Previous 2.6 ×10⁹/L',
      ),
      DemoLab(
        testName: 'Platelets',
        uploadDate: 'Cycle 7, day 1',
        value: '210 ×10⁹/L',
        normalRange: '150–400',
        status: 'NORMAL',
        previous: 'Previous 224 ×10⁹/L',
      ),
      DemoLab(
        testName: 'ALT',
        uploadDate: 'Cycle 7, day 1',
        value: '54 U/L',
        normalRange: '7–35',
        status: 'HIGH',
        previous: 'Previous 38 U/L (cycle 6, day 1)',
      ),
    ],
    talkingPoints: [
      DemoTalkingPoint(
        english:
            "Numbness in her fingers went from 2 to 7 out of 10 over 10 days and stopped daily tasks on 3 of the last 4 days. In her words: \"I cannot do my buttons in the morning, and it did not go away between the two cycles.\"",
        arabic:
            'ارتفع تنميل أصابعها من 2 إلى 7 من 10 خلال 10 أيام وعطّل مهامها اليومية في 3 من آخر 4 أيام. بكلماتها: «لا أستطيع إغلاق أزرار ثيابي صباحاً، ولم يختفِ التنميل بين الدورتين».',
        checklistItem: 'Ask about: numbness and how it affects daily tasks',
        flagLevel: 'HIGH',
        patientWordsUsed: true,
      ),
      DemoTalkingPoint(
        english:
            'Pain reached 7 out of 10 on days 3 and 4 after infusion. She took paracetamol on 2 of those 4 days and said she forgot on the other 2.',
        arabic:
            'بلغ الألم 7 من 10 في اليومين الثالث والرابع بعد الجلسة. تناولت الباراسيتامول في يومين من أصل أربعة، وذكرت أنها نسيت في اليومين الآخرين.',
        checklistItem: 'Ask about: how she manages pain in the days after infusion',
        flagLevel: 'MODERATE',
        patientWordsUsed: false,
      ),
      DemoTalkingPoint(
        english:
            'Two blood values are outside the lab range: hemoglobin is below it (10.8, previous 11.6) and ALT is above it (54, previous 38). Rehlah shows the values only. It does not interpret them.',
        arabic:
            'قيمتان في تحليل الدم خارج نطاق المختبر: الهيموغلوبين أقل منه (10.8، السابق 11.6) وALT أعلى منه (54، السابق 38). تعرض رحلة القيم فقط ولا تفسّرها.',
        checklistItem: 'Ask about: whether any repeat blood tests are planned',
        flagLevel: 'MODERATE',
        patientWordsUsed: false,
      ),
    ],
  ),

  // ── Report 2 — REHLAH-CMF-001 · Layla ──────────────────────────────────────
  DemoReport(
    code: 'REHLAH-CMF-001',
    patientName: 'Layla',
    diagnosis: 'Breast cancer · Grade II · Triple negative',
    protocol: 'CMF',
    cycleLabel: 'Cycle 1 of 6',
    phaseEnglish: 'Day 3 after infusion · mouth and stomach window',
    phaseArabic: 'اليوم الثالث بعد الجلسة · فترة الفم والمعدة',
    daysSinceInfusion: 3,
    nadirActive: false,
    nadirWindow: 'Days 8–14',
    checkinsCompleted: 12,
    checkinsTotalDays: 14,
    appointmentLabel: 'Nurse review · in 4 days',
    protocolContext:
        'CMF, first cycle: day 3 after infusion. The low blood count window (days 8 to 14) has not started. She checked in on 12 of the last 14 days, including the 11 days before treatment.',
    protocolContextArabic:
        'بروتوكول CMF، الدورة الأولى: اليوم الثالث بعد الجلسة. لم تبدأ فترة انخفاض الدم (من اليوم 8 إلى 14). سجّلت المتابعة في 12 يوماً من آخر 14 يوماً، منها الأيام الـ11 السابقة للعلاج.',
    symptomSummary:
        'What changed since treatment: mouth sores appeared on day 2 and reached 5 out of 10. Nausea rose to 5 out of 10 on day 3. Appetite worsened from 0 to 5 out of 10 (higher means more trouble). No fever reported.',
    symptomSummaryArabic:
        'ما تغيّر منذ بدء العلاج: ظهرت قروح الفم في اليوم الثاني وبلغت 5 من 10. ارتفع الغثيان إلى 5 من 10 في اليوم الثالث. ساءت الشهية من 0 إلى 5 من 10 (الرقم الأعلى يعني صعوبة أكبر). لم تُبلّغ عن حمّى.',
    trends: [
      DemoTrend(
        symptom: 'Mouth sores',
        symptomArabic: 'قروح الفم',
        values: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 5, 5],
        note: 'Started on day 2',
      ),
      DemoTrend(
        symptom: 'Nausea',
        symptomArabic: 'الغثيان',
        values: [0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 2, 2, 5],
        note: 'Highest on day 3',
      ),
      DemoTrend(
        symptom: 'Appetite problem',
        symptomArabic: 'ضعف الشهية',
        values: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 5, 5],
        note: 'Up from 0 to 5',
      ),
      DemoTrend(
        symptom: 'Fatigue',
        symptomArabic: 'الإرهاق',
        values: [0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 2, 2, 2],
        note: 'Mild',
      ),
    ],
    alerts: [
      DemoAlert(
        symptom: 'Mouth sores',
        level: 'MODERATE',
        detail:
            '5 of 10 on days 2 and 3. She said it makes eating hard on both days. Draft rule: a score of 5 or more.',
      ),
      DemoAlert(
        symptom: 'Nausea',
        level: 'MODERATE',
        detail:
            '5 of 10 on day 3, up from 2 of 10. She did not take ondansetron on day 3.',
      ),
      DemoAlert(
        symptom: 'Fever and infection signs',
        level: 'STABLE',
        detail: 'No fever or chills reported.',
      ),
    ],
    medications: [
      DemoMedication(
        name: 'Ondansetron 8 mg (days 1 to 3)',
        takenDays: 2,
        totalDays: 3,
        missedDates: ['Day 3'],
        missedReason: 'Felt too sick',
      ),
    ],
    labs: [
      DemoLab(
        testName: 'Hemoglobin',
        uploadDate: 'Before cycle 1',
        value: '12.4 g/dL',
        normalRange: '12.0–15.5',
        status: 'NORMAL',
        previous: 'First result',
      ),
      DemoLab(
        testName: 'Neutrophils',
        uploadDate: 'Before cycle 1',
        value: '3.4 ×10⁹/L',
        normalRange: '1.8–7.7',
        status: 'NORMAL',
        previous: 'First result',
      ),
      DemoLab(
        testName: 'Platelets',
        uploadDate: 'Before cycle 1',
        value: '262 ×10⁹/L',
        normalRange: '150–400',
        status: 'NORMAL',
        previous: 'First result',
      ),
      DemoLab(
        testName: 'Creatinine',
        uploadDate: 'Before cycle 1',
        value: '68 µmol/L',
        normalRange: '45–90',
        status: 'NORMAL',
        previous: 'First result',
      ),
    ],
    talkingPoints: [
      DemoTalkingPoint(
        english:
            "Mouth sores appeared on day 2 and reached 5 out of 10, and her appetite problem rose from 0 to 5. In her words: \"It hurts to swallow, so I only drank tea today.\"",
        arabic:
            'ظهرت قروح الفم في اليوم الثاني وبلغت 5 من 10، وارتفعت مشكلة الشهية من 0 إلى 5. بكلماتها: «البلع يؤلمني، فلم أشرب اليوم سوى الشاي».',
        checklistItem: 'Ask about: mouth sores and how much she is eating and drinking',
        flagLevel: 'MODERATE',
        patientWordsUsed: true,
      ),
      DemoTalkingPoint(
        english:
            'Nausea rose to 5 out of 10 on day 3. She took ondansetron on 2 of 3 days and said she felt too sick on day 3.',
        arabic:
            'ارتفع الغثيان إلى 5 من 10 في اليوم الثالث. تناولت الأوندانسيترون في يومين من ثلاثة وذكرت أنها كانت متعبة جداً في اليوم الثالث.',
        checklistItem: 'Ask about: what helps when she is too sick to take tablets',
        flagLevel: 'MODERATE',
        patientWordsUsed: false,
      ),
      DemoTalkingPoint(
        english:
            'Blood tests before cycle 1 are all within the lab range. These are her first results, so there is nothing to compare yet.',
        arabic:
            'جميع تحاليل الدم قبل الدورة الأولى ضمن نطاق المختبر. هذه نتائجها الأولى، فلا توجد قيم سابقة للمقارنة.',
        checklistItem: 'Ask about: when the next blood tests are due',
        flagLevel: 'STABLE',
        patientWordsUsed: false,
      ),
    ],
  ),

  // ── Report 3 — REHLAH-REC-001 · Amira ──────────────────────────────────────
  DemoReport(
    code: 'REHLAH-REC-001',
    patientName: 'Amira',
    diagnosis: 'Breast cancer · Grade II · ER+/PR+',
    protocol: 'AC-T (AC phase)',
    cycleLabel: 'Cycle 4 of 8',
    phaseEnglish: 'Day 18 · recovery week before cycle 5',
    phaseArabic: 'اليوم 18 · أسبوع التعافي قبل الدورة 5',
    daysSinceInfusion: 18,
    nadirActive: false,
    nadirWindow: 'Days 6–14 · passed',
    checkinsCompleted: 12,
    checkinsTotalDays: 14,
    appointmentLabel: 'Consultation · in 3 days',
    protocolContext:
        'AC-T, AC phase: cycle 4 of 8, day 18. The low blood count window has passed. She checked in on 12 of the last 14 days.',
    protocolContextArabic:
        'بروتوكول AC-T، مرحلة AC: الدورة 4 من 8، اليوم 18. انتهت فترة انخفاض الدم. سجّلت المتابعة في 12 يوماً من آخر 14 يوماً.',
    symptomSummary:
        'What changed in 14 days: fatigue eased from 7 to 2 out of 10. Low mood was reported at 5 out of 10 on 6 of the 14 days, mostly in the evening. No fever reported.',
    symptomSummaryArabic:
        'ما تغيّر خلال 14 يوماً: خفّ الإرهاق من 7 إلى 2 من 10. أبلغت عن مزاج منخفض بدرجة 5 من 10 في 6 أيام من 14، غالباً في المساء. لم تُبلّغ عن حمّى.',
    trends: [
      DemoTrend(
        symptom: 'Fatigue',
        symptomArabic: 'الإرهاق',
        values: [7, 7, 5, 5, 5, 5, 5, 2, 2, 2, -1, 2, 2, 2],
        note: 'Down from 7 to 2',
      ),
      DemoTrend(
        symptom: 'Low mood',
        symptomArabic: 'انخفاض المزاج',
        values: [5, 5, 2, 2, 5, 5, 2, 2, 5, 5, -1, 2, 2, 5],
        note: '5 on 6 of 14 days',
      ),
      DemoTrend(
        symptom: 'Sleep problem',
        symptomArabic: 'صعوبة النوم',
        values: [2, 2, 2, 2, 5, 2, 2, 2, 5, 2, -1, 2, 2, 2],
        note: 'Mild',
      ),
    ],
    alerts: [
      DemoAlert(
        symptom: 'Low mood',
        level: 'MODERATE',
        detail:
            '5 of 10 on 6 of 14 days. Draft rule: a score of 5 or more on 3 days or more in 14 days.',
      ),
      DemoAlert(
        symptom: 'Fatigue',
        level: 'STABLE',
        detail: 'Down from 7 to 2 of 10 over 14 days.',
      ),
      DemoAlert(
        symptom: 'Fever and infection signs',
        level: 'STABLE',
        detail: 'No fever or chills reported.',
      ),
    ],
    medications: [
      DemoMedication(
        name: 'Paracetamol 1 g (when needed)',
        takenDays: 2,
        totalDays: 2,
        missedDates: [],
        missedReason: '',
      ),
    ],
    labs: [
      DemoLab(
        testName: 'Hemoglobin',
        uploadDate: 'Cycle 4, day 15',
        value: '11.2 g/dL',
        normalRange: '12.0–15.5',
        status: 'LOW',
        previous: 'Previous 11.5 g/dL (cycle 3, day 15)',
      ),
      DemoLab(
        testName: 'Neutrophils',
        uploadDate: 'Cycle 4, day 15',
        value: '2.1 ×10⁹/L',
        normalRange: '1.8–7.7',
        status: 'NORMAL',
        previous: 'Previous 2.0 ×10⁹/L',
      ),
      DemoLab(
        testName: 'Platelets',
        uploadDate: 'Cycle 4, day 15',
        value: '188 ×10⁹/L',
        normalRange: '150–400',
        status: 'NORMAL',
        previous: 'Previous 195 ×10⁹/L',
      ),
    ],
    talkingPoints: [
      DemoTalkingPoint(
        english:
            "She reported low mood at 5 out of 10 on 6 of 14 days, mostly in the evening. In her words: \"I feel flat in the evenings and I cry without a reason.\"",
        arabic:
            'أبلغت عن مزاج منخفض بدرجة 5 من 10 في 6 أيام من 14، غالباً في المساء. بكلماتها: «أشعر بالفتور في المساء وأبكي دون سبب».',
        checklistItem: 'Ask about: mood and who supports her at home',
        flagLevel: 'MODERATE',
        patientWordsUsed: true,
      ),
      DemoTalkingPoint(
        english:
            'Fatigue eased from 7 to 2 out of 10 over the 14 days, and she reported no fever.',
        arabic:
            'خفّ الإرهاق من 7 إلى 2 من 10 خلال 14 يوماً، ولم تُبلّغ عن حمّى.',
        checklistItem: 'Ask about: how she has been sleeping',
        flagLevel: 'STABLE',
        patientWordsUsed: false,
      ),
      DemoTalkingPoint(
        english:
            'Hemoglobin is below the lab range (11.2, previous 11.5). Neutrophils and platelets are within it. Rehlah shows the values only.',
        arabic:
            'الهيموغلوبين أقل من نطاق المختبر (11.2، السابق 11.5). الخلايا العدلة والصفائح ضمنه. تعرض رحلة القيم فقط.',
        checklistItem: 'Ask about: whether any repeat blood tests are planned before cycle 5',
        flagLevel: 'STABLE',
        patientWordsUsed: false,
      ),
    ],
  ),
];
