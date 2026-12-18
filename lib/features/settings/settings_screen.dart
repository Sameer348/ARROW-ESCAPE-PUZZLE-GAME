import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final app = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
            'All completed levels, stars, scores, hints and daily streaks will be erased. '
            'This cannot be undone. Settings are kept.'),
        actions: [
          TextButton(
              key: const ValueKey('reset-cancel'),
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          FilledButton(
            key: const ValueKey('reset-confirm'),
            style: FilledButton.styleFrom(backgroundColor: ctx.gameColors.blocked),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await app.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(behavior: SnackBarBehavior.floating, content: Text('Progress has been reset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.settings;
    final c = context.gameColors;

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 6),
              child: Text(title.toUpperCase(),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: c.textMuted, letterSpacing: 1)),
            ),
            Material(
              color: c.board,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: c.boardBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(children: children),
            ),
          ]),
        );

    Widget toggle(String key, IconData icon, String title, bool value, ValueChanged<bool> onChanged) =>
        SwitchListTile(
          key: ValueKey(key),
          secondary: Icon(icon),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          value: value,
          onChanged: onChanged,
        );

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenHeader(title: 'Settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  section('Audio & feel', [
                    toggle('setting-sound', Icons.volume_up_rounded, 'Sound effects', s.sound,
                        (v) => app.updateSettings((s) => s.sound = v)),
                    toggle('setting-music', Icons.music_note_rounded, 'Background music', s.music,
                        (v) => app.updateSettings((s) => s.music = v)),
                    toggle('setting-haptics', Icons.vibration_rounded, 'Haptic feedback', s.haptics,
                        (v) => app.updateSettings((s) => s.haptics = v)),
                  ]),
                  section('Theme', [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SegmentedButton<ThemeMode>(
                        key: const ValueKey('setting-theme'),
                        segments: const [
                          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_rounded), label: Text('Light')),
                          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_rounded), label: Text('Dark')),
                          ButtonSegment(
                              value: ThemeMode.system, icon: Icon(Icons.brightness_auto_rounded), label: Text('System')),
                        ],
                        selected: {s.themeMode},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) => app.updateSettings((s) => s.themeMode = v.first),
                      ),
                    ),
                  ]),
                  section('Progress', [
                    ListTile(
                      leading: const Icon(Icons.lightbulb_rounded),
                      title: const Text('Hints available', style: TextStyle(fontWeight: FontWeight.w700)),
                      trailing: Text('${app.progress.hints}',
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ),
                    ListTile(
                      key: const ValueKey('setting-reset'),
                      leading: Icon(Icons.delete_forever_rounded, color: c.blocked),
                      title: Text('Reset game progress',
                          style: TextStyle(fontWeight: FontWeight.w700, color: c.blocked)),
                      onTap: () => _confirmReset(context),
                    ),
                  ]),
                  section('About', [
                    ListTile(
                      key: const ValueKey('setting-privacy'),
                      leading: const Icon(Icons.privacy_tip_rounded),
                      title: const Text('Privacy Policy', style: TextStyle(fontWeight: FontWeight.w700)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).pushNamed(Routes.privacy),
                    ),
                    ListTile(
                      key: const ValueKey('setting-terms'),
                      leading: const Icon(Icons.description_rounded),
                      title: const Text('Terms of Service', style: TextStyle(fontWeight: FontWeight.w700)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).pushNamed(Routes.terms),
                    ),
                    const ListTile(
                      leading: Icon(Icons.info_rounded),
                      title: Text('Version', style: TextStyle(fontWeight: FontWeight.w700)),
                      trailing: Text('${AppConstants.appVersion} (${AppConstants.buildNumber})',
                          key: ValueKey('setting-version')),
                    ),
                  ]),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
