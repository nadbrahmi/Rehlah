import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/content/guide_videos.dart';
import '../../../../core/utils/tr.dart';
import '../../../../theme/rehlah_theme.dart';

/// Plays one short guide. With a video file it plays the video; without one it
/// shows the same script as big swipeable cards.
class GuideVideoScreen extends StatefulWidget {
  final String id;
  const GuideVideoScreen({super.key, required this.id});

  @override
  State<GuideVideoScreen> createState() => _GuideVideoScreenState();
}

class _GuideVideoScreenState extends State<GuideVideoScreen> {
  VideoPlayerController? _vc;
  final _page = PageController();
  int _i = 0;

  @override
  void initState() {
    super.initState();
    final v = GuideVideos.byId(widget.id);
    if (v != null && v.url.isNotEmpty) {
      _vc = VideoPlayerController.networkUrl(Uri.parse(v.url))
        ..initialize().then((_) {
          if (mounted) setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _vc?.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = GuideVideos.byId(widget.id);
    final ar = Tr.isAr(context);
    if (v == null) return const Scaffold(body: SizedBox.shrink());
    final lines = ar ? v.linesAr : v.linesEn;
    return Scaffold(
      backgroundColor: RColors.sand50,
      appBar: AppBar(
        backgroundColor: RColors.sand50,
        elevation: 0,
        foregroundColor: RColors.sand900,
        title: Text(ar ? v.titleAr : v.titleEn, style: RText.h3),
      ),
      body: _vc != null ? _video() : _cards(lines, ar),
    );
  }

  Widget _video() {
    final c = _vc!;
    if (!c.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)),
        const SizedBox(height: 16),
        IconButton(
          iconSize: 56,
          icon: Icon(c.value.isPlaying
              ? Icons.pause_circle_outline
              : Icons.play_circle_outline),
          onPressed: () => setState(() =>
              c.value.isPlaying ? c.pause() : c.play()),
        ),
      ]),
    );
  }

  Widget _cards(List<String> lines, bool ar) {
    return Column(children: [
      Expanded(
        child: PageView.builder(
          controller: _page,
          itemCount: lines.length,
          onPageChanged: (n) => setState(() => _i = n),
          itemBuilder: (_, n) => Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: RColors.surface,
                borderRadius: RRadius.mdBR,
                border: Border.all(color: RColors.sand200),
              ),
              child: Text(lines[n],
                  textAlign: TextAlign.center,
                  style: RText.h1.copyWith(fontSize: 26, height: 1.3)),
            ),
          ),
        ),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var n = 0; n < lines.length; n++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: n == _i ? RColors.teal700 : RColors.sand200,
            ),
          ),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Text(
          ar ? 'الفيديو قادم قريباً. اسحبي للمتابعة.' : 'Video coming soon. Swipe to continue.',
          style: RText.small.copyWith(color: RColors.sand500),
        ),
      ),
    ]);
  }
}
