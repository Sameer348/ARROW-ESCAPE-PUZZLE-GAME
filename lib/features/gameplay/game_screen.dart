import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/rendering/puzzle_board.dart';
import '../../models/game_state.dart';
import '../../models/level_model.dart';
import '../../models/world_model.dart';
import '../completion/completion_dialog.dart';
import 'game_controller.dart';
import 'game_dialogs.dart';
import 'game_hud.dart';

/// What to play.
class GameArgs {
  const GameArgs.campaign(int this.levelId, {this.resume = false}) : daily = false;
  const GameArgs.daily()
      : levelId = null,
        resume = false,
        daily = true;

  final int? levelId;
  final bool daily;

  /// Restore the saved in-progress session for this level if possible.
  final bool resume;
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.args});
  final GameArgs args;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameController? _controller;
  Object? _loadError;
  bool _dialogOpen = false;
  GamePhase? _handledPhase;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _onAppHidden);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final app = AppScope.read(context);
    try {
      final LevelModel level;
      if (widget.args.daily) {
        level = app.levels.dailyFor(app.now());
      } else {
        level = await app.levels.loadLevel(widget.args.levelId!);
      }
      if (!mounted) return;
      final session = app.progress.session;
      final resume = widget.args.resume && session != null && session.levelId == level.id;
      final controller = GameController(level: level, app: app, resumeFrom: resume ? session : null);
      controller.addListener(_onControllerChanged);
      setState(() => _controller = controller);
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller?.removeListener(_onControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _onAppHidden() {
    final c = _controller;
    if (c != null && c.phase == GamePhase.ready && !_dialogOpen) _openPause();
  }

  String get _title {
    final c = _controller!;
    return c.isDaily ? 'Daily Puzzle' : 'Level ${c.level.id}';
  }

  String get _subtitle {
    final c = _controller!;
    if (c.isDaily) return c.level.dailyKey!;
    final w = worldForLevel(c.level.id);
    return 'World ${w.id} · ${w.name} · ${levelNumberInWorld(c.level.id)}/$kLevelsPerWorld';
  }

  void _onControllerChanged() {
    final c = _controller!;
    final phase = c.phase;
    if (phase == _handledPhase) {
      setState(() {});
      return;
    }
    if (phase == GamePhase.completed && c.reward != null) {
      _handledPhase = phase;
      Future.delayed(const Duration(milliseconds: 250), _showCompletion);
    } else if (phase == GamePhase.failed) {
      _handledPhase = phase;
      Future.delayed(const Duration(milliseconds: 300), _showGameOver);
    } else if (phase != GamePhase.completed && phase != GamePhase.failed) {
      _handledPhase = null;
    }
    setState(() {});
  }

  Future<void> _showCompletion() async {
    final c = _controller;
    if (!mounted || c == null) return;
    _dialogOpen = true;
    final hasNext = !c.isDaily && c.level.id < kTotalLevels;
    final action = await showGameDialog<CompletionAction>(
      context,
      CompletionDialog(
        title: c.isDaily ? 'Daily Complete!' : 'Level Complete!',
        levelLabel: c.isDaily ? 'Daily Puzzle · ${c.level.dailyKey}' : _subtitle,
        reward: c.reward!,
        moves: c.engine.moves,
        par: c.level.par,
        hasNext: hasNext,
        isDaily: c.isDaily,
      ),
    );
    _dialogOpen = false;
    if (!mounted) return;
    switch (action) {
      case CompletionAction.next:
        Navigator.of(context).pushReplacementNamed(Routes.game,
            arguments: GameArgs.campaign(c.level.id + 1));
      case CompletionAction.replay:
        c.restart();
      case CompletionAction.home || null:
        _goHome();
    }
  }

  Future<void> _showGameOver() async {
    final c = _controller;
    if (!mounted || c == null) return;
    _dialogOpen = true;
    final action = await showGameDialog<GameOverAction>(
      context,
      GameOverDialog(levelTitle: _title, arrowsLeft: c.engine.remainingArrows),
    );
    _dialogOpen = false;
    if (!mounted) return;
    if (action == GameOverAction.retry) {
      c.restart();
    } else {
      _goHome();
    }
  }

  Future<void> _openPause() async {
    final c = _controller;
    if (c == null || _dialogOpen || c.engine.isFinished) return;
    c.pause();
    _dialogOpen = true;
    final action = await showGameDialog<PauseAction>(context, PauseDialog(levelTitle: _title));
    _dialogOpen = false;
    if (!mounted) return;
    c.resume();
    switch (action) {
      case PauseAction.restart:
        c.restart();
      case PauseAction.home:
        _goHome();
      case PauseAction.resume || null:
        break;
    }
  }

  void _goHome() => Navigator.of(context).popUntil((r) => r.isFirst);

  Future<void> _onHint() async {
    final c = _controller!;
    final outcome = await c.useHint();
    if (!mounted) return;
    if (outcome == HintOutcome.noneLeft) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('No hints left. Every 5 levels and each daily puzzle earn more.'),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = _controller;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: c == null
              ? Center(
                  child: _loadError != null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text('Could not load this level.\n$_loadError', textAlign: TextAlign.center),
                        )
                      : const CircularProgressIndicator(),
                )
              : Column(children: [
                  GameTopBar(
                    title: _title,
                    subtitle: _subtitle,
                    lives: c.engine.lives,
                    maxLives: c.engine.maxLives,
                    removed: c.engine.removedArrows,
                    total: c.engine.totalArrows,
                    onBack: _goHome,
                  ),
                  if (!c.isDaily && c.level.id <= 2 && c.engine.removedArrows == 0)
                    const _TutorialTip(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: TickerMode(
                        enabled: c.phase != GamePhase.paused,
                        child: PuzzleBoard(controller: c),
                      ),
                    ),
                  ),
                  GameToolbar(
                    hints: app.progress.hints,
                    canUndo: c.engine.canUndo,
                    canAct: c.phase == GamePhase.ready,
                    onUndo: c.undo,
                    onHint: _onHint,
                    onRestart: c.restart,
                    onPause: _openPause,
                  ),
                ]),
        ),
      ),
    );
  }
}

class _TutorialTip extends StatelessWidget {
  const _TutorialTip();

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.hint.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(Icons.touch_app_rounded, color: c.hint),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Tap an arrow to slide it out. It only escapes if nothing is in its way — '
              'a blocked tap costs a life.',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ]),
      ),
    );
  }
}
