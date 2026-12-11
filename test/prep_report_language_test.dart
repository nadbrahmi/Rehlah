import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/utils/user_session.dart';
import 'package:rehlah/features/care/appointments/presentation/screens/prep_report_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _hasArabic(String s) => RegExp(r'[؀-ۿ]').hasMatch(s);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<List<String>> texts(WidgetTester t, String lang) async {
    final s = UserSession();
    s.language = lang;
    s.exampleCode = 'REHLAH-ACT-003';
    await t.binding.setSurfaceSize(const Size(420, 2400));
    await t.pumpWidget(const MaterialApp(home: PrepReportScreen()));
    await t.pump(const Duration(milliseconds: 300));
    return t
        .widgetList<Text>(find.byType(Text))
        .map((w) => w.data ?? '')
        .toList();
  }

  testWidgets('English setting shows no Arabic text', (t) async {
    final all = await texts(t, 'en');
    expect(all.where(_hasArabic), isEmpty);
  });

  testWidgets('Arabic setting still shows English until Arabic is signed off',
      (t) async {
    final all = await texts(t, 'ar');
    expect(all.where(_hasArabic), isEmpty);
  });
}
