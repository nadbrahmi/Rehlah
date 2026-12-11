import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rehlah/core/utils/shell_screen.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/features/profile/presentation/screens/profile_screen.dart';
import 'package:rehlah/theme/rehlah_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app() {
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      ShellRoute(
        builder: (c, s, child) => ShellScreen(child: child),
        routes: [
          GoRoute(path: '/', builder: (c, s) => const Scaffold(body: Text('HOME'))),
          GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
        ],
      ),
    ],
  );
  return MaterialApp.router(theme: buildRehlahTheme(), routerConfig: router);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Save changes in the protocol sheet keeps the Profile page',
      (tester) async {
    tester.view.physicalSize = const Size(820, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    UserSession().treatmentPhase = 'In chemotherapy';

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Protocol'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Protocol'));
    await tester.pumpAndSettle();
    expect(find.text('UPDATE PROTOCOL'), findsOneWidget);

    await tester.tap(find.text('TC').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('UPDATE PROTOCOL'), findsNothing);
    expect(find.text('Protocol'), findsWidgets);
  });

  testWidgets('Picking a phase keeps the Profile page', (tester) async {
    tester.view.physicalSize = const Size(820, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    UserSession().treatmentPhase = 'Just diagnosed';

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Treatment phase'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Treatment phase'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In radiotherapy'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(UserSession().treatmentPhase, 'In radiotherapy');
    expect(find.text('Treatment phase'), findsWidgets);
  });
}
