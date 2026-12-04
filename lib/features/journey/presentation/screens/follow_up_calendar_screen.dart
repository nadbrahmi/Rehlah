import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/journey_service.dart';
import '../../../../core/utils/tr.dart';
import '../../../../core/utils/user_session.dart';
import '../../../../theme/rehlah_theme.dart';

/// The patient's check-ups and follow-up visits after treatment. The care team
/// sets the schedule. The app only shows it and lets the patient tick items off.
class FollowUpCalendarScreen extends StatefulWidget {
  const FollowUpCalendarScreen({super.key});

  @override
  State<FollowUpCalendarScreen> createState() => _FollowUpCalendarScreenState();
}

class _FollowUpCalendarScreenState extends State<FollowUpCalendarScreen> {
  List<FollowUpCheck> _checks = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = UserSession().supabasePatientId ?? '';
    final list = await JourneyService.fetchFollowUps(id);
    if (!mounted) return;
    setState(() {
      _checks = list;
      _loading = false;
    });
  }

  Future<void> _toggle(FollowUpCheck c, bool done) async {
    final id = UserSession().supabasePatientId ?? '';
    // Update the screen first, then undo if the database does not confirm.
    setState(() {
      _checks = _checks
          .map((x) => x.id == c.id ? x.copyWith(done: done) : x)
          .toList();
    });
    final ok = await JourneyService.setFollowUpDone(
        checkId: c.id, patientId: id, done: done);
    if (!ok && mounted) {
      setState(() {
        _checks = _checks
            .map((x) => x.id == c.id ? x.copyWith(done: !done) : x)
            .toList();
      });
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(Tr.t(context, 'تعذر الحفظ. حاول مرة أخرى.',
              'Could not save. Please try again.')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final upcoming = _checks
        .where((c) => !c.done && !c.dueDate.isBefore(startOfToday))
        .toList();
    final overdue = _checks
        .where((c) => !c.done && c.dueDate.isBefore(startOfToday))
        .toList();
    final done = _checks.where((c) => c.done).toList();

    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        title: Text(
          Tr.t(context, 'فحوصاتك ومواعيد المتابعة',
              'Your check-ups and follow-up visits'),
          style: RText.h3,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  Tr.t(
                    context,
                    'فريق رعايتك يضع هذا الجدول. إذا تغير موعد، اتبع ما يقوله فريقك.',
                    'Your care team sets this schedule. If a date changes, follow what your team tells you.',
                  ),
                  style: RText.small
                      .copyWith(color: RColors.sand500, height: 1.5),
                ),
                const SizedBox(height: 12),
                if (_checks.isEmpty)
                  Text(
                    Tr.t(
                      context,
                      'لم يضف فريقك فحوصاتك بعد. اطلب منهم جدول المتابعة.',
                      'Your care team has not added your check-ups yet. Ask them for your follow-up schedule.',
                    ),
                    style: RText.body,
                  ),
                if (overdue.isNotEmpty) ...[
                  _heading(context, 'تجاوزت موعدها', 'Past their date'),
                  ...overdue.map((c) => _tile(context, c, overdue: true)),
                ],
                if (upcoming.isNotEmpty) ...[
                  _heading(context, 'القادمة', 'Coming up'),
                  ...upcoming.map((c) => _tile(context, c)),
                ],
                if (done.isNotEmpty) ...[
                  _heading(context, 'تمت', 'Done'),
                  ...done.map((c) => _tile(context, c)),
                ],
              ],
            ),
    );
  }

  Widget _heading(BuildContext context, String ar, String en) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(Tr.t(context, ar, en), style: RText.h2),
    );
  }

  Widget _tile(BuildContext context, FollowUpCheck c, {bool overdue = false}) {
    final date = DateFormat('d MMM yyyy').format(c.dueDate);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: c.done ? RColors.sand100 : RColors.surface,
        borderRadius: RRadius.mdBR,
        border: Border.all(
          color: overdue ? RColors.clay300 : RColors.sand200,
          width: 0.8,
        ),
      ),
      child: CheckboxListTile(
        value: c.done,
        onChanged: (v) => _toggle(c, v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: RColors.teal700,
        title: Text(
          c.kind,
          style: RText.body.copyWith(
            fontWeight: FontWeight.w700,
            decoration: c.done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          c.notes.isEmpty ? date : '$date · ${c.notes}',
          style: RText.small.copyWith(
            color: overdue ? RColors.clay700 : RColors.sand500,
          ),
        ),
      ),
    );
  }
}
