// Surgery and reconstruction guide (breast cancer).
//
// STATUS: DRAFT. This text is neutral patient education. It explains options
// and never says which one to choose. It must be reviewed by a breast or
// plastic surgeon before any patient sees it. Text in [square brackets] is
// hospital-specific and must be confirmed by the surgeon or the hospital.
//
// Sources used for the draft (patient information, checked 2026-12-04):
//   HAS and INCa (France): "Reconstruction mammaire: de la réflexion à la
//     décision" decision aid, and the INCa/HAS patient brochure (March 2023)
//   Ligue contre le cancer (France): "La reconstruction du sein après un cancer"
//   Deutsche Krebsgesellschaft patient portal (Germany): breast cancer follow-up
//   Geneva University Hospitals (HUG, Switzerland): abdominal flap
//   Macmillan Cancer Support: what to expect after breast reconstruction
//   Cancer Research UK: types of reconstruction, using body tissue
//   BAPRAS: breast reconstruction recovery
//   Cambridge University Hospitals NHS: breast reconstruction
//   National Cancer Institute and American Cancer Society: flap types, questions
// Figures are typical ranges from these sources. They differ by hospital and
// by person, so each one is followed by a [Surgeon: ...] confirmation.
//
// Rules for editing this file:
//   * Every option shows good things to know AND things to think about.
//   * "No reconstruction" is a real option with the same weight as the others.
//   * No statistics, no ranking, no "best", no "should".
//   * A pack is shown to patients only when status is approved.

import 'what_to_expect_content.dart' show ContentStatus;

class GuideOption {
  final String id;
  final String title;
  final String summary;
  final List<String> goodToKnow;
  final List<String> thinkAbout;

  const GuideOption({
    required this.id,
    required this.title,
    required this.summary,
    required this.goodToKnow,
    required this.thinkAbout,
  });
}

class SurgeryGuidePack {
  final String id;
  final String version;
  final ContentStatus status;
  final List<String> intro;
  final List<GuideOption> options;
  final String timingTitle;
  final List<String> timing;
  final List<String> askSurgeon;
  final List<String> bringToVisit;
  final List<String> whenToCall;
  final List<String> sources;

  const SurgeryGuidePack({
    required this.id,
    required this.version,
    required this.status,
    required this.intro,
    required this.options,
    required this.timingTitle,
    required this.timing,
    required this.askSurgeon,
    required this.bringToVisit,
    required this.whenToCall,
    required this.sources,
  });
}

class SurgeryGuideContent {
  SurgeryGuideContent._();

  static const SurgeryGuidePack pack = SurgeryGuidePack(
    id: 'breast_surgery_reconstruction',
    version: '0.2',
    status: ContentStatus.draft,
    intro: [
      'This guide explains the main choices after a breast cancer diagnosis, so you can talk with your surgeon with confidence. It does not tell you which one to choose.',
      'The right choice depends on your health, your cancer treatment and what matters to you. Not every option suits everyone. Your surgeon will tell you which ones suit you. You do not have to decide everything today.',
    ],
    options: [
      GuideOption(
        id: 'implant',
        title: 'Implant-based reconstruction',
        summary:
            'A silicone or saline implant is used to recreate the shape of the breast. Sometimes a temporary expander is placed first and replaced by the implant later.',
        goodToKnow: [
          'The operation is usually simpler than a flap operation, with shorter scars that stay on the breast. A stay of up to 2 nights is typical, and some centres do it as a day case. [Surgeon: your stay and recovery]',
          'It does not need a second surgical site on your body.',
          'It is often done in stages. If an expander is used, it is filled with saline at clinic visits, then replaced by the implant in a second operation, often some months later. [Surgeon: timing]',
        ],
        thinkAbout: [
          'An implant is a foreign body. Further surgery is more likely than with reconstruction using your own tissue. The capsule around an implant can tighten and harden, and implants can rupture or leak. French guidance gives about 10 years as the usual time to consider replacement, though an implant in good condition can stay longer. [Surgeon: how long implants usually last, and the checks needed, such as ultrasound or MRI]',
          'Radiotherapy can increase complications and affect how the result looks. If you may need radiotherapy, ask whether an implant suits you, and when.',
          'You may need more than one operation to reach the final result.',
        ],
      ),
      GuideOption(
        id: 'diep',
        title: 'Your own tissue from the abdomen (DIEP flap)',
        summary:
            'Skin and fat from your lower abdomen, without the abdominal muscle, are moved to your chest to form a new breast. Small blood vessels are joined again under a microscope. This is called microsurgery.',
        goodToKnow: [
          'It uses your own tissue, so no implant is needed.',
          'Unlike a TRAM flap, a DIEP flap does not take the abdominal muscle.',
        ],
        thinkAbout: [
          'It is a long operation, often 5 to 10 hours, and recovery is longer than for an implant. A stay of up to about a week is typical, recovery is often around 7 weeks, and the tummy can take 6 months or more to feel supple again. [Surgeon: your stay and recovery]',
          'It leaves a scar and a second area to heal on your abdomen. Some people have a weaker tummy wall afterwards. This is less likely than with a TRAM flap, because the muscle stays in place. A compression garment is usually worn for some weeks.',
          'Blood clots can block the vessels that feed the flap. Some people go back to theatre within the first days. Losing the flap is rare. [Surgeon: how the flap is checked in hospital]',
          'It needs a surgeon trained in microsurgery, so fewer places offer it. [Hospital: is DIEP offered here, and who performs it?]',
          'Not everyone is suitable. Your surgeon will look at your general health, your body shape, any earlier surgery and any planned radiotherapy.',
        ],
      ),
      GuideOption(
        id: 'other_flaps',
        title: 'Other flap options',
        summary:
            'Tissue from other parts of the body can also be used. A flap from the back (latissimus dorsi) can be used with or without an implant. A TRAM flap uses lower abdominal tissue including muscle.',
        goodToKnow: [
          'There are several flap types, so if one is not suitable for you, another may be.',
        ],
        thinkAbout: [
          'Each type has its own scars and recovery. A back (latissimus dorsi) flap leaves a scar of about 15 cm on the back, usually means up to 5 days in hospital, and about 6 weeks or more to recover. Arm weakness is possible. [Surgeon: which flap types are offered here]',
          'A TRAM flap takes abdominal muscle. Geneva University Hospitals notes that the DIEP flap has largely replaced it because of problems at the donor site.',
        ],
      ),
      GuideOption(
        id: 'none',
        title: 'No reconstruction',
        summary:
            'Some people choose not to have a reconstruction. Some choose a flat closure, where the chest is closed smoothly after the mastectomy. Some use an external breast form instead. [Surgeon or breast care nurse: external forms available here]',
        goodToKnow: [
          'The operation and recovery are shorter than with a reconstruction.',
          'You can still decide later, even years after surgery. Many people also choose touch-ups to the flat chest. [Surgeon: confirm for your case]',
        ],
        thinkAbout: [
          'It is a personal choice, and there is no wrong answer.',
          'Talk about how you feel with your care team. Many people find it helpful to speak with someone who has been through it.',
        ],
      ),
    ],
    timingTitle: 'When can reconstruction be done?',
    timing: [
      'Immediate reconstruction is done at the same time as the mastectomy. Delayed reconstruction is done after the mastectomy has healed, often after other treatment is finished.',
      'If you are likely to need radiotherapy after surgery, ask your team how that affects the timing and the type of reconstruction. Radiotherapy can increase the risk of complications and affect how the result looks.',
      'Some hospitals offer a middle path, where a temporary reconstruction is placed at the time of the mastectomy and the final one is decided after radiotherapy. [Surgeon: is this offered here?]',
      'Reconstruction usually happens in about 3 stages: the breast shape, then a nipple and areola if wanted, then touch-ups. Each stage has at least one operation and some weeks of recovery, and stages are often 3 to 6 months apart. [Surgeon: your stages]',
      'A nipple can usually be made from your own tissue from a few months after the breast is rebuilt, as a small operation that is often day case. A tattoo can follow a few weeks later. A stick-on nipple needs no surgery. [Surgeon: your timing]',
      'Chemotherapy is not delayed by reconstruction, even when it starts the same day as the mastectomy. If you smoke, your team will ask you to stop several weeks before and after. [Surgeon: confirm for your case]',
      'Taking one step at a time is a valid choice. A delayed reconstruction gives you more time to decide and lets you focus on treatment first.',
      'Current evidence does not show that reconstruction raises the risk of the cancer coming back. It rarely hides a return of the cancer. [Surgeon: confirm]',
      'A reconstructed breast will look and feel different from the breast that was removed, and it will not be exactly the same as your other breast.',
    ],
    askSurgeon: [
      'Which types of reconstruction could suit me, and which could not? Why?',
      'Do you suggest immediate or delayed reconstruction for me, given my treatment plan?',
      'Might I need radiotherapy, and how would it affect my options?',
      'Will reconstruction change the timing of my other treatment, such as chemotherapy?',
      'How many operations might I need, and how long is each recovery?',
      'What are the risks and possible complications, and what should I watch for afterwards?',
      'Can I see photos of results, including some months after surgery? Can I speak to someone who has had this operation?',
      'How often do you perform this operation?',
      'What would the result look and feel like compared with my other breast?',
      'What follow-up care and exercises will I need?',
      'What does it cost, and will my insurance cover it? [Hospital: insurance and cost]',
      'What happens if I decide not to have reconstruction, or to wait?',
    ],
    bringToVisit: [
      'A family member or friend, to listen and to help you remember.',
      'Your written questions. Write more down as you think of them.',
      'A list of your medicines and any earlier surgery.',
      'Your pathology or scan reports, if you have them.',
    ],
    whenToCall: [
      'Heat, redness, pain, swelling or a change in colour around the breast or the scar.',
      'Fluid coming from the wound.',
      'A temperature above 38°C, or shivering and feeling generally unwell.',
      'Swelling or pain that keeps getting worse, which can mean bleeding under the wound.',
      'If you are having chemotherapy, also call your chemotherapy team straight away if you feel unwell.',
      '[Hospital: the number to call, day and night]',
    ],
    sources: [
      'HAS and INCa (France): Reconstruction mammaire, de la réflexion à la décision; patient brochure, March 2023',
      'Ligue contre le cancer (France): La reconstruction du sein après un cancer',
      'Deutsche Krebsgesellschaft patient portal (Germany): breast cancer follow-up',
      'Geneva University Hospitals (Switzerland): breast reconstruction with an abdominal flap',
      'Macmillan Cancer Support: what to expect after breast reconstruction',
      'Cancer Research UK: breast reconstruction (types and timing)',
      'National Cancer Institute: What is breast reconstruction?',
      'American Cancer Society: reconstruction surgery and questions to ask your surgeon',
      'Cambridge University Hospitals NHS: breast reconstruction patient information',
      'BAPRAS: public information on breast reconstruction',
    ],
  );
}
