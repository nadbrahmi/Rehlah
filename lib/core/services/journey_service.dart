import 'package:supabase_flutter/supabase_flutter.dart';

/// A specialist listed by the patient's hospital. Not a ranking or a
/// recommendation: the hospital enters these rows.
class Specialist {
  final String id;
  final String name;
  final String specialty;
  final List<String> procedures;
  final List<String> languages;
  final String phone;
  final String notes;

  const Specialist({
    required this.id,
    required this.name,
    required this.specialty,
    required this.procedures,
    required this.languages,
    required this.phone,
    required this.notes,
  });

  factory Specialist.fromMap(Map<String, dynamic> m) => Specialist(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? '').toString(),
        specialty: (m['specialty'] ?? '').toString(),
        procedures: _strings(m['procedures']),
        languages: _strings(m['languages']),
        phone: (m['phone'] ?? '').toString(),
        notes: (m['notes'] ?? '').toString(),
      );
}

/// One check-up on the patient's follow-up calendar (scan, blood test, visit).
class FollowUpCheck {
  final String id;
  final String kind;
  final DateTime dueDate;
  final bool done;
  final String notes;

  const FollowUpCheck({
    required this.id,
    required this.kind,
    required this.dueDate,
    required this.done,
    required this.notes,
  });

  FollowUpCheck copyWith({bool? done}) => FollowUpCheck(
        id: id,
        kind: kind,
        dueDate: dueDate,
        done: done ?? this.done,
        notes: notes,
      );

  /// Returns null when the row has no usable date.
  static FollowUpCheck? fromMap(Map<String, dynamic> m) {
    final due = DateTime.tryParse((m['due_date'] ?? '').toString());
    if (due == null) return null;
    return FollowUpCheck(
      id: (m['id'] ?? '').toString(),
      kind: (m['kind'] ?? '').toString(),
      dueDate: DateTime(due.year, due.month, due.day),
      done: m['done'] == true,
      notes: (m['notes'] ?? '').toString(),
    );
  }
}

List<String> _strings(dynamic v) {
  if (v is List) return v.map((e) => e.toString()).toList();
  return const [];
}

/// Reads and writes the journey tables. Every method fails quietly and
/// returns an empty result, so a network problem never breaks a screen.
class JourneyService {
  JourneyService._();

  static bool get _available {
    try {
      Supabase.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Active specialists for [hospitalName], sorted by name.
  static Future<List<Specialist>> fetchSpecialists(String hospitalName) async {
    if (!_available || hospitalName.trim().isEmpty) return const [];
    try {
      final rows = await Supabase.instance.client
          .from('specialists')
          .select()
          .eq('hospital_name', hospitalName.trim())
          .eq('active', true)
          .order('name');
      return (rows as List)
          .map((r) => Specialist.fromMap(Map<String, dynamic>.from(r as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// All follow-up checks for one patient, soonest first.
  /// Goes through a database function, so patients cannot list other patients' rows.
  static Future<List<FollowUpCheck>> fetchFollowUps(String patientId) async {
    if (!_available || patientId.isEmpty) return const [];
    try {
      final rows = await Supabase.instance.client
          .rpc('get_follow_ups', params: {'p_patient_id': patientId});
      final list = <FollowUpCheck>[];
      for (final r in (rows as List)) {
        final c = FollowUpCheck.fromMap(Map<String, dynamic>.from(r as Map));
        if (c != null) list.add(c);
      }
      list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return list;
    } catch (_) {
      return const [];
    }
  }

  /// Marks a check as done or not done. Returns true when the database confirms it.
  static Future<bool> setFollowUpDone({
    required String checkId,
    required String patientId,
    required bool done,
  }) async {
    if (!_available || checkId.isEmpty || patientId.isEmpty) return false;
    try {
      final res = await Supabase.instance.client.rpc('set_follow_up_done',
          params: {'p_id': checkId, 'p_patient_id': patientId, 'p_done': done});
      return res == true;
    } catch (_) {
      return false;
    }
  }

  /// Saves the patient's stage and plan. Priorities are never sent.
  static Future<bool> saveProfile({
    required String patientId,
    required String stage,
    required String plan,
  }) async {
    if (!_available || patientId.isEmpty) return false;
    try {
      final r = await Supabase.instance.client.rpc('save_journey_profile',
          params: {'p_patient_id': patientId, 'p_stage': stage, 'p_plan': plan});
      return r == true;
    } catch (_) {
      return false;
    }
  }
}
