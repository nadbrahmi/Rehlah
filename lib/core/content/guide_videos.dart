// Short guide videos (about 1 to 2 minutes each).
//
// STATUS: DRAFT. Until the hospital or surgeon supplies a video file, each
// guide plays as a swipeable set of big one-line cards (same script, no audio).
// To add a video, set [url] to the file's address. Nothing else changes.
// Every line is neutral: it explains, it never says what to choose.
// [Surgeon: confirm each script before filming.]

class GuideVideo {
  final String id;
  final String titleEn;
  final String titleAr;
  final int seconds;
  final String url; // empty until a video is supplied
  final List<String> linesEn;
  final List<String> linesAr;

  const GuideVideo({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.seconds,
    this.url = '',
    required this.linesEn,
    required this.linesAr,
  });
}

class GuideVideos {
  static const all = <GuideVideo>[
    GuideVideo(
      id: 'options',
      titleEn: 'Your surgery options',
      titleAr: 'خيارات الجراحة',
      seconds: 90,
      linesEn: [
        'There is more than one kind of surgery.',
        'Some keep part of the breast.',
        'Some remove the whole breast.',
        'Your surgeon explains what fits your case.',
      ],
      linesAr: [
        'هناك أكثر من نوع من الجراحة.',
        'بعضها يحافظ على جزء من الثدي.',
        'وبعضها يستأصل الثدي كله.',
        'يشرح لك جراحك ما يناسب حالتك.',
      ],
    ),
    GuideVideo(
      id: 'rebuild',
      titleEn: 'Rebuilding the breast',
      titleAr: 'إعادة بناء الثدي',
      seconds: 100,
      linesEn: [
        'Rebuilding is a choice, not a duty.',
        'It can be done at the same time, or later.',
        'Some use an implant. Some use your own tissue.',
        'Not rebuilding is also a real choice.',
      ],
      linesAr: [
        'إعادة البناء خيار وليست واجباً.',
        'يمكن إجراؤها في نفس الوقت أو لاحقاً.',
        'بعضها بغرسة وبعضها بنسيج من جسمك.',
        'عدم إعادة البناء خيار حقيقي أيضاً.',
      ],
    ),
    GuideVideo(
      id: 'visit',
      titleEn: 'Before your visit',
      titleAr: 'قبل موعدك',
      seconds: 60,
      linesEn: [
        'Write your questions down first.',
        'Bring someone you trust.',
        'Ask what recovery looks like for you.',
        'There are no silly questions.',
      ],
      linesAr: [
        'اكتبي أسئلتك قبل الموعد.',
        'اصطحبي شخصاً تثقين به.',
        'اسألي كيف سيكون تعافيك.',
        'لا يوجد سؤال سخيف.',
      ],
    ),
  ];

  static GuideVideo? byId(String id) {
    for (final v in all) {
      if (v.id == id) return v;
    }
    return null;
  }
}
