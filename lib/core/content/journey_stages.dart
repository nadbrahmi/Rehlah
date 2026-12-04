// The patient journey as a list of stages. Each stage matches one of the
// treatment phases the app already stores in UserSession.treatmentPhase.
//
// The order is the typical path. A real plan can differ, for example when
// chemotherapy comes before surgery. The timeline card says so.

class JourneyStage {
  /// Must equal one of AppConfig.treatmentPhases (the first value).
  final String phase;
  final String labelEn;
  final String labelAr;

  const JourneyStage({
    required this.phase,
    required this.labelEn,
    required this.labelAr,
  });
}

class JourneyStages {
  JourneyStages._();

  static const List<JourneyStage> all = [
    JourneyStage(phase: 'Just diagnosed', labelEn: 'Diagnosis', labelAr: 'التشخيص'),
    JourneyStage(phase: 'Awaiting treatment plan', labelEn: 'Planning', labelAr: 'خطة العلاج'),
    JourneyStage(phase: 'Post-surgery recovery', labelEn: 'Surgery and recovery', labelAr: 'الجراحة والتعافي'),
    JourneyStage(phase: 'In chemotherapy', labelEn: 'Chemotherapy', labelAr: 'العلاج الكيميائي'),
    JourneyStage(phase: 'In radiotherapy', labelEn: 'Radiotherapy', labelAr: 'العلاج الإشعاعي'),
    JourneyStage(phase: 'Monitoring / surveillance', labelEn: 'After treatment', labelAr: 'بعد العلاج'),
  ];

  /// Index of the stage for [phase], or -1 when the phase is unknown.
  static int indexOf(String phase) {
    for (var i = 0; i < all.length; i++) {
      if (all[i].phase == phase) return i;
    }
    return -1;
  }
}
