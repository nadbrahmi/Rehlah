import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/utils/app_router.dart';
import 'package:rehlah/core/utils/invite_codes.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/theme/rehlah_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks every example patient through the main screens. Any layout overflow
/// or error is reported with the patient, the screen and the widget at fault.
const _screens = <String>[
  '/', '/checkin', '/what-to-do-now', '/care', '/care/labs',
  '/care/medications', '/care/appointments', '/profile',
];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('every example patient opens the main screens', timeout: const Timeout(Duration(minutes: 3)), (tester) async {
    tester.view.physicalSize = const Size(820, 1700);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final problems = <String>{};
    final old = FlutterError.onError;
    String where = '';
    Future<void> settle() async {
      // Some screens animate forever, so pumpAndSettle would never return.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    FlutterError.onError = (d) {
      final text = d.toString();
      final m = RegExp(r'lib/[A-Za-z0-9_/]+\.dart:\d+').firstMatch(text);
      problems.add('$where :: ${d.exceptionAsString().split("\n").first} '
          '${m?.group(0) ?? ""}');
    };
    final router = appRouter;
    try {
    for (final p in InviteCodes.all) {
      InviteCodes.apply(p);
      await tester.pumpWidget(MaterialApp.router(
          theme: buildRehlahTheme(), routerConfig: router));
      await settle();
      for (final path in _screens) {
        where = '${p.code} $path';
        router.go(path);
        await settle();
      }
      if (UserSession().name != p.name) {
        problems.add('${p.code}: name is "${UserSession().name}" after the walk, expected "${p.name}"');
      }
    }
    } finally {
      FlutterError.onError = old;
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
