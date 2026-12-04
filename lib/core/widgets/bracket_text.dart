import 'package:flutter/material.dart';

import '../../theme/rehlah_theme.dart';

/// Body text for draft content. When [highlightBrackets] is true, [bracketed]
/// items (hospital or surgeon details still to be confirmed) get a yellow
/// background so a reviewer can see what is unfinished.
class BracketText extends StatelessWidget {
  final String text;
  final bool highlightBrackets;
  final bool muted;

  const BracketText(
    this.text, {
    super.key,
    this.highlightBrackets = false,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final base = RText.small.copyWith(
      color: muted ? RColors.sand500 : RColors.sand700,
      height: 1.55,
    );
    if (!highlightBrackets) return Text(text, style: base);

    final spans = <TextSpan>[];
    final re = RegExp(r'\[[^\]]+\]');
    var last = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(TextSpan(
        text: m.group(0),
        style: TextStyle(
          backgroundColor: RColors.saffron500.withValues(alpha: 0.35),
        ),
      ));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return RichText(text: TextSpan(style: base, children: spans));
  }
}

/// Small "DRAFT" label shown on unapproved content.
class DraftChip extends StatelessWidget {
  const DraftChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: RColors.saffron500.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        'DRAFT · not approved',
        style: RText.small.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 11,
          color: RColors.sand900,
        ),
      ),
    );
  }
}
