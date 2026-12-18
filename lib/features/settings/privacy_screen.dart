import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/legal_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import 'legal_widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    final theme = Theme.of(context);

    Widget item(IconData icon, String title, String body) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(body, style: TextStyle(color: c.textMuted, height: 1.35)),
              ]),
            ),
          ]),
        );

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenHeader(title: 'Privacy Policy'),
            Expanded(
              child: ListView(
                key: const ValueKey('privacy-list'),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(children: [
                      Icon(Icons.verified_user_rounded, color: theme.colorScheme.primary, size: 36),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          AppConstants.privacyStatement,
                          key: ValueKey('privacy-statement'),
                          style: TextStyle(fontWeight: FontWeight.w800, height: 1.35),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  item(Icons.wifi_off_rounded, 'Works fully offline',
                      'The app has no internet permission. Levels, daily puzzles, sounds and settings are all inside the app.'),
                  item(Icons.person_off_rounded, 'No personal information',
                      'No account, login, name, email, phone number, location, contacts, camera or microphone access.'),
                  item(Icons.block_rounded, 'No ads, no tracking',
                      'No advertising, analytics, crash-reporting or tracking SDKs, and no advertising identifier.'),
                  item(Icons.phone_android_rounded, 'What is stored on your device',
                      'Only game progress (unlocked levels, stars, best scores, hints, daily streak) and your settings. '
                      'This data never leaves your device. You can erase it in Settings → Reset game progress, '
                      'or by uninstalling the app.'),
                  const SizedBox(height: 8),
                  Text('Full privacy policy',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  const LegalSections(sections: LegalText.privacy),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
