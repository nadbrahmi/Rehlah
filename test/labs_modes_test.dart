import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/utils/models.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/features/care/labs/presentation/screens/lab_results_screen.dart';
import 'package:rehlah/theme/rehlah_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a lab panel survives a round trip and remembers who entered it', () {
    final r = LabResult(
      id: 'x', panelName: 'CBC', date: DateTime(2026, 12, 1), source: 'patient',
      metrics: const [
        LabMetric(name: 'Hemoglobin', value: 11.5, unit: 'g/dL',
            normalMin: 12, normalMax: 16),
      ],
    );
    final back = LabResult.fromJson(r.toJson())!;
    expect(back.byPatient, isTrue);
    expect(back.metrics.single.value, 11.5);
    expect(back.metrics.single.normalMin, 12);
  });

  testWidgets('self-onboarded patient with no results sees an add option',
      (tester) async {
    final s = UserSession();
    s.supabasePatientId = null;
    s.initDefaultLabs();
    await tester.pumpWidget(MaterialApp(
        theme: buildRehlahTheme(), home: const LabResultsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Add first result'), findsOneWidget);
    expect(find.text('No lab results yet'), findsOneWidget);
  });

  testWidgets('care-team patient sees a read-only screen', (tester) async {
    final s = UserSession();
    s.supabasePatientId = 'abc';
    s.initDefaultLabs();
    await tester.pumpWidget(MaterialApp(
        theme: buildRehlahTheme(), home: const LabResultsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Add first result'), findsNothing);
    expect(find.byKey(const Key('labs_empty_text')), findsOneWidget);
    s.supabasePatientId = null;
  });
}
