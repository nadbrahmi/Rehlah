import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/call_care_team.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../theme/rehlah_theme.dart';

/// "What To Do Now": the patient taps the symptom that is bothering her and
/// sees one fixed action. No AI, no free text.
///
/// DRAFT. The symptom list and the action are placeholders until the clinical
/// advisor signs them. Today every choice gives the same safe action: call
/// the care team. The app never says a symptom is fine, and never says
/// "go to hospital". [Advisor: confirm the list, the wording, and whether any
/// choice needs a different action.]
class WhatToDoNowScreen extends StatefulWidget {
  const WhatToDoNowScreen({super.key});

  @override
  State<WhatToDoNowScreen> createState() => _WhatToDoNowScreenState();
}

class _WhatToDoNowScreenState extends State<WhatToDoNowScreen> {
  static const symptoms = <(String, String)>[
    ('Fever or chills', 'حمّى أو قشعريرة'),
    ('Trouble breathing', 'صعوبة في التنفس'),
    ('Cannot keep drinks down', 'لا أستطيع إبقاء السوائل'),
    ('Mouth sores, cannot eat or drink', 'قروح في الفم، لا أستطيع الأكل أو الشرب'),
    ('Pain that is not settling', 'ألم لا يهدأ'),
    ('Something else worries me', 'شيء آخر يقلقني'),
  ];

  int? _picked;

  @override
  Widget build(BuildContext context) {
    final phone = UserSession().careTeamPhone.trim();
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        title: Text(Tr.t(context, 'ماذا أفعل الآن؟', 'What should I do now?'),
            style: RText.h3),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(Tr.t(context, 'ما الذي يزعجك الآن؟', 'What is bothering you?'),
              style: RText.h2),
          const SizedBox(height: 12),
          for (var i = 0; i < symptoms.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: RRadius.mdBR,
                onTap: () => setState(() => _picked = i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: _picked == i ? RColors.saffron100 : RColors.surface,
                    borderRadius: RRadius.mdBR,
                    border: Border.all(
                        color: _picked == i ? RColors.saffron500 : RColors.sand200),
                  ),
                  child: Text(
                      Tr.t(context, symptoms[i].$2, symptoms[i].$1),
                      style: RText.body),
                ),
              ),
            ),
          if (_picked != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: RColors.surface,
                borderRadius: RRadius.mdBR,
                border: Border.all(color: RColors.saffron500, width: 1.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                    Tr.t(context, 'اتصلي بفريق رعايتك الآن.',
                        'Call your care team now.'),
                    key: const Key('wtdn_action'),
                    style: RText.h2),
                const SizedBox(height: 8),
                Text(
                  phone.isEmpty
                      ? Tr.t(context, 'اسألي فريقك عن رقم التواصل.',
                          'Ask your care team for their contact number.')
                      : phone,
                  style: RText.body,
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.phone),
                    label: Text(Tr.t(context, 'اتصلي الآن', 'Call now')),
                    onPressed: () => callCareTeam(phone),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: Text(Tr.t(context, 'انسخي الرقم', 'Copy number')),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: phone));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(Tr.t(context, 'تم النسخ', 'Copied'))));
                    },
                  ),
                ],
              ]),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            Tr.t(context, 'مسودة بانتظار موافقة المستشار الطبي.',
                'Draft, waiting for the medical advisor to sign.'),
            style: RText.small.copyWith(color: RColors.sand500),
          ),
        ],
      ),
    );
  }
}
