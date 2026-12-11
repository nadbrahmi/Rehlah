import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/features/checkin/presentation/screens/checkin_screen.dart';
import 'package:rehlah/theme/rehlah_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Check-in shows labelled steps, no slider, no streak wording',
      (tester) async {
    tester.view.physicalSize = const Size(820, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    UserSession().treatmentPhase = 'In chemotherapy';

    await tester.pumpWidget(MaterialApp(
        theme: buildRehlahTheme(), home: const CheckInScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(Slider), findsNothing);
    expect(find.text('Mild'), findsWidgets);
    expect(find.textContaining('streak'), findsNothing);

    await tester.ensureVisible(find.text('Severe').first);
    await tester.tap(find.text('Severe').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
