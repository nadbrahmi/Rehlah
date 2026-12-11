import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/content/guide_videos.dart';
import 'package:rehlah/features/journey/presentation/screens/guide_video_screen.dart';
import 'package:rehlah/theme/rehlah_theme.dart';

void main() {
  test('guide scripts are short, paired in Arabic, and neutral', () {
    final banned = RegExp(
        r'\b(best|better|worse|should|we recommend|recommended)\b',
        caseSensitive: false);
    expect(GuideVideos.all.any((v) => v.group == 'chemo'), isTrue);
    for (final v in GuideVideos.all) {
      expect(v.linesEn.length, v.linesAr.length);
      for (final t in v.linesEn) {
        expect(t.split(' ').length <= 10, isTrue, reason: t);
        expect(banned.hasMatch(t), isFalse, reason: t);
      }
    }
  });

  testWidgets('without a video file the guide shows swipeable cards',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: buildRehlahTheme(), home: const GuideVideoScreen(id: 'options')));
    await tester.pumpAndSettle();
    expect(find.text(GuideVideos.byId('options')!.linesEn.first), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text(GuideVideos.byId('options')!.linesEn[1]), findsOneWidget);
  });
}
