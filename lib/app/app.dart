import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import 'app_controller.dart';
import 'routes.dart';

class ArrowEscapeApp extends StatefulWidget {
  const ArrowEscapeApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<ArrowEscapeApp> createState() => _ArrowEscapeAppState();
}

class _ArrowEscapeAppState extends State<ArrowEscapeApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    widget.controller.audio.startMusic();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) => widget.controller.audio
          .onAppLifecycle(foreground: state == AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.controller.audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.controller.settings.themeMode,
          initialRoute: Routes.home,
          onGenerateRoute: Routes.onGenerateRoute,
          builder: (context, child) {
            // Respect the user's font size but cap it so layouts never break.
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.25),
              ),
              child: child!,
            );
          },
        ),
      ),
    );
  }
}
