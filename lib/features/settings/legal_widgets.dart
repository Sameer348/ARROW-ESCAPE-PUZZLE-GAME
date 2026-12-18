import 'package:flutter/material.dart';

import '../../core/constants/legal_text.dart';
import '../../core/theme/app_theme.dart';

/// "Last updated" line plus numbered sections of a legal document.
class LegalSections extends StatelessWidget {
  const LegalSections({super.key, required this.sections});
  final List<LegalSection> sections;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Last updated: ${LegalText.lastUpdated}', style: TextStyle(color: c.textMuted, fontSize: 12)),
      const SizedBox(height: 12),
      for (final s in sections)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.title,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: theme.colorScheme.primary)),
            const SizedBox(height: 4),
            SelectableText(s.body, style: TextStyle(color: c.textMuted, height: 1.4)),
          ]),
        ),
    ]);
  }
}
