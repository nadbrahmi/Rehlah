import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/services/journey_service.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../theme/rehlah_theme.dart';

/// Specialists listed by the patient's own hospital. This is not a ranking and
/// not a recommendation. The hospital adds and removes the entries.
class SpecialistDirectoryScreen extends StatefulWidget {
  const SpecialistDirectoryScreen({super.key});

  @override
  State<SpecialistDirectoryScreen> createState() =>
      _SpecialistDirectoryScreenState();
}

class _SpecialistDirectoryScreenState extends State<SpecialistDirectoryScreen> {
  late final Future<List<Specialist>> _future;

  @override
  void initState() {
    super.initState();
    _future = JourneyService.fetchSpecialists(UserSession().hospitalName);
  }

  @override
  Widget build(BuildContext context) {
    final hospital = UserSession().hospitalName;
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        title: Text(
          Tr.t(context, 'أخصائيو مستشفاك', 'Specialists at your hospital'),
          style: RText.h3,
        ),
      ),
      body: FutureBuilder<List<Specialist>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? const <Specialist>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                Tr.t(
                  context,
                  '$hospital يضع هذه القائمة. هي ليست ترتيباً ولا توصية. يمكن لفريق رعايتك إحالتك.',
                  '$hospital provides this list. It is not a ranking or a recommendation. Your care team can refer you.',
                ),
                style: RText.small.copyWith(color: RColors.sand500, height: 1.5),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                Text(
                  Tr.t(
                    context,
                    'لم يضف مستشفاك أخصائيين بعد. اسأل فريق رعايتك.',
                    'Your hospital has not added specialists yet. Ask your care team.',
                  ),
                  style: RText.body,
                )
              else
                ...list.map((s) => _card(context, s)),
            ],
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, Specialist s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RColors.surface,
        borderRadius: RRadius.mdBR,
        border: Border.all(color: RColors.sand200, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.name, style: RText.h3),
          const SizedBox(height: 2),
          Text(s.specialty,
              style: RText.small.copyWith(color: RColors.sand500)),
          if (s.procedures.isNotEmpty) ...[
            const SizedBox(height: 8),
            _chips(s.procedures, RColors.teal50),
          ],
          if (s.languages.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${Tr.t(context, 'اللغات', 'Languages')}: ${s.languages.join(', ')}',
              style: RText.small.copyWith(color: RColors.sand700),
            ),
          ],
          if (s.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(s.notes,
                style: RText.small.copyWith(color: RColors.sand700, height: 1.5)),
          ],
          if (s.phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.phone_rounded,
                  size: 16, color: RColors.teal700),
              const SizedBox(width: 6),
              Expanded(child: Text(s.phone, style: RText.small)),
              IconButton(
                tooltip: Tr.t(context, 'نسخ الرقم', 'Copy number'),
                icon: const Icon(Icons.copy_rounded,
                    size: 18, color: RColors.teal700),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: s.phone));
                  if (context.mounted) {
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(
                        content:
                            Text(Tr.t(context, 'تم نسخ الرقم', 'Number copied')),
                      ),
                    );
                  }
                },
              ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _chips(List<String> items, Color bg) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items
          .map((t) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(t, style: RText.small.copyWith(fontSize: 12)),
              ))
          .toList(),
    );
  }
}
