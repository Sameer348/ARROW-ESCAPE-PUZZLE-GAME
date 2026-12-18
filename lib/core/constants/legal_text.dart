/// Full texts of the Privacy Policy and Terms of Service shown inside the
/// app. Keep them in step with store/google_play/privacy_policy.html and
/// terms_of_service.html (the PDF versions used for the store listings).
class LegalSection {
  const LegalSection(this.title, this.body);
  final String title;
  final String body;
}

class LegalText {
  const LegalText._();

  static const String contactEmail = 'officiallsatyammishra@gmail.com';
  static const String lastUpdated = '18 December 2026';

  static const List<LegalSection> privacy = [
    LegalSection('1. Information we collect',
        'None. Arrow Escape does not collect any personal or device information, and nothing is sent from '
            'your device to us or to anyone else. There is no account or sign-in, no advertising ID, and no '
            'advertising, analytics, crash-reporting or tracking software. The app has no internet access.'),
    LegalSection('2. Information stored only on your device',
        'To remember your game, the app saves your completed levels, stars, best scores, hints, daily '
            'puzzle streak, the level you are playing and your settings (sound, music, vibration, theme) in its '
            'private storage on your device. This data never leaves your device.'),
    LegalSection('3. Permissions',
        'The app requests no user permissions. It does not use the internet, location, camera, microphone, '
            'contacts, notifications or storage.'),
    LegalSection('4. Sharing and selling of data',
        'Because no data is collected, nothing is shared with or sold to third parties.'),
    LegalSection('5. Deleting your data',
        'Use Settings → Reset game progress, or uninstall the app. Either one permanently removes all saved data.'),
    LegalSection("6. Children's privacy",
        'The game is suitable for everyone and collects no information from anyone, including children under 13.'),
    LegalSection('7. Changes to this policy',
        'If this policy changes, the updated version will be shown in the app and on the store listing with a '
            'new "Last updated" date.'),
    LegalSection('8. Contact',
        'If you have any questions about this privacy policy, please contact us at: $contactEmail'),
  ];

  static const List<LegalSection> terms = [
    LegalSection('1. Acceptance of terms',
        'By downloading, installing or playing Arrow Escape ("the Game") you agree to these Terms of Service. '
            'If you do not agree, please do not use the Game.'),
    LegalSection('2. Licence to use',
        'We grant you a personal, non-exclusive, non-transferable, revocable licence to install and play the '
            'Game on devices you own or control, for personal and non-commercial use only.'),
    LegalSection('3. What you may not do',
        'You may not copy, modify, sell, rent, redistribute or publish the Game or any part of it; reverse '
            'engineer or decompile it except where the law allows; or use it for any unlawful purpose.'),
    LegalSection('4. Ownership',
        'The Game, including its levels, artwork, sounds, music and code, is owned by the developer and '
            'protected by copyright and other laws. These terms do not give you any ownership rights.'),
    LegalSection('5. Free game, no purchases',
        'The Game is free. It has no ads, no in-app purchases and no subscriptions. Hints, stars and other '
            'in-game items have no real-world money value and cannot be exchanged or transferred.'),
    LegalSection('6. Your game data',
        'Your progress is stored only on your device. We cannot recover it if you uninstall the app, reset '
            'your progress, or lose or change your device. See the Privacy Policy for details.'),
    LegalSection('7. Disclaimer',
        'The Game is provided "as is" and "as available", without warranties of any kind. We do not promise '
            'that it will be error-free or always available.'),
    LegalSection('8. Limitation of liability',
        'To the fullest extent allowed by law, the developer is not liable for any indirect, incidental or '
            'consequential damages arising from your use of, or inability to use, the Game.'),
    LegalSection('9. Changes and termination',
        'We may update the Game or these terms at any time. Continuing to play after an update means you accept '
            'the new terms. You can stop using the Game at any time by uninstalling it.'),
    LegalSection('10. Contact', 'Questions about these terms? Contact us at: $contactEmail'),
  ];
}
