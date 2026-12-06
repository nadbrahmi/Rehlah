import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rehlah/core/utils/app_router.dart';
import 'package:rehlah/core/utils/invite_codes.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/theme/rehlah_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks every example patient through the main screens. A screen that throws
/// (overflow, null, missing data) fails the test and names the patient.
const _screens = <String>[
  '/', '/checkin', '/what-to-do-now', '/care', '/care/labs',
  '/care/medications', '/care/appointments', '/profile',
];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final p in InviteCodes.all) {
    testWidgets('example patient ${p.code} opens the main screens',
        (tester) async {
      tester.view.physicalSize = const Size(820, 1700);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      InviteCodes.apply(p);
      final router = appRouter;
      await tester.pumpWidget(MaterialApp.router(
          theme: buildRehlahTheme(), routerConfig: router));
      await tester.pumpAndSettle();

      for (final path in _screens) {
        router.go(path);
        await tester.pumpAndSettle();
        final err = tester.takeException();
        expect(err, isNull, reason: '${p.code} at $path: $err');
      }
      expect(UserSession().name, p.name);
    });
  }
}
