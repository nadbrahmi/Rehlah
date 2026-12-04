import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/features/journey/presentation/screens/what_to_do_now_screen.dart';
import 'package:rehlah/theme/rehlah_theme.dart';

void main() {
  testWidgets('tapping a symptom shows one fixed action: call the care team',
      (tester) async {
    UserSession().careTeamPhone = '+971 4 000 0000';
    await tester.pumpWidget(MaterialApp(
        theme: buildRehlahTheme(), home: const WhatToDoNowScreen()));
    expect(find.byKey(const Key('wtdn_action')), findsNothing);
    await tester.tap(find.text('Fever or chills'));
    await tester.pumpAndSettle();
    expect(find.text('Call your care team now.'), findsOneWidget);
    expect(find.text('+971 4 000 0000'), findsOneWidget);
    await tester.tap(find.text('Pain that is not settling'));
    await tester.pumpAndSettle();
    expect(find.text('Call your care team now.'), findsOneWidget);
  });
}
