import 'package:flutter/material.dart';

import '../../theme/rehlah_theme.dart';

PreferredSizeWidget journeyAppBar(String title) => AppBar(
      backgroundColor: RColors.sand50,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: RColors.sand900,
      title: Text(title, style: RText.h3),
    );

/// White rounded card with a thin border. Tappable when [onTap] is set.
class JCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color color;
  final Color borderColor;

  const JCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.only(bottom: 10),
    this.color = RColors.surface,
    this.borderColor = RColors.sand200,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: RRadius.mdBR,
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return InkWell(
      onTap: onTap,
      borderRadius: RRadius.mdBR,
      child: box,
    );
  }
}

/// Full-width button. Filled teal by default, outlined when [filled] is false.
class JButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;

  const JButton(this.label, {super.key, this.onTap, this.filled = true});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        borderRadius: RRadius.mdBR,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: filled
                ? (enabled ? RColors.teal700 : RColors.sand300)
                : RColors.surface,
            borderRadius: RRadius.mdBR,
            border: filled
                ? null
                : Border.all(color: RColors.teal100, width: 1.5),
          ),
          child: Center(
            child: Text(
              label,
              style: RText.body.copyWith(
                fontWeight: FontWeight.w700,
                color: filled ? Colors.white : RColors.teal700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row that opens a tool: title, one line of help, chevron.
class JTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool draft;

  const JTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.draft = false,
  });

  @override
  Widget build(BuildContext context) {
    return JCard(
      onTap: onTap,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(title,
                    style: RText.body.copyWith(fontWeight: FontWeight.w700)),
              ),
              if (draft) ...[
                const SizedBox(width: 6),
                const _DraftPill(),
              ],
            ]),
            const SizedBox(height: 2),
            Text(subtitle,
                style: RText.small.copyWith(color: RColors.sand500, height: 1.4)),
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: RColors.sand500),
      ]),
    );
  }
}

class _DraftPill extends StatelessWidget {
  const _DraftPill();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: RColors.saffron100,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text('DRAFT',
            style: RText.small.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: RColors.saffron700)),
      );
}

/// Soft teal panel for reassurance lines.
class JComfort extends StatelessWidget {
  final String headline;
  final String body;
  const JComfort({super.key, required this.headline, required this.body});

  @override
  Widget build(BuildContext context) {
    return JCard(
      color: RColors.teal50,
      borderColor: RColors.teal100,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(headline, style: RText.h3),
        const SizedBox(height: 4),
        Text(body, style: RText.body.copyWith(height: 1.45)),
      ]),
    );
  }
}
