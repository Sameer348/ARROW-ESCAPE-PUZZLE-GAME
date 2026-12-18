import 'package:flutter/material.dart';

import '../../core/constants/legal_text.dart';
import '../../core/widgets/common_widgets.dart';
import 'legal_widgets.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenHeader(title: 'Terms of Service'),
            Expanded(
              child: ListView(
                key: const ValueKey('terms-list'),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: const [LegalSections(sections: LegalText.terms)],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
