import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/rehlah_theme.dart';
import '../config/env.dart';

/// Home entry to the tips cards preview. Draft content, so it only shows in
/// review builds (SHOW_DRAFT_CONTENT=true).
class CareCardsEntry extends StatelessWidget {
  const CareCardsEntry({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Env.showDraftContent) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: InkWell(
        borderRadius: RRadius.mdBR,
        onTap: () => context.push('/care/cards'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RColors.surface,
            borderRadius: RRadius.mdBR,
            border: Border.all(color: RColors.sand200, width: 0.8),
          ),
          child: Row(children: [
            const Icon(Icons.spa_outlined, color: RColors.teal700),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tips for how you feel',
                      style: RText.body.copyWith(fontWeight: FontWeight.w700)),
                  Text('Food, activity and side effects · draft preview',
                      style: RText.small.copyWith(color: RColors.sand500)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: RColors.sand400),
          ]),
        ),
      ),
    );
  }
}
