import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';
import '../widgets/action_buttons.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gradient_background.dart';
import '../widgets/hint_card.dart';
import '../widgets/number_pad.dart';
import '../widgets/penguin_face.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import '../widgets/sudoku_grid.dart';
import 'game_layout.dart';
import 'win_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final GameNotifier _game;
  late final Timer _clock;
  late final Timer _cheer;
  late final AppLifecycleListener _lifecycle;
  Timer? _messageTimer;
  String? _message;
  PenguinMood _mood = PenguinMood.neutral;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _game = ref.read(gameProvider.notifier);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _game.tick());
    _cheer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (ref.read(gameProvider).isPlaying) _say(_cheers, PenguinMood.happy);
    });
    // Leaving the app pauses the game, so the clock only counts play time.
    _lifecycle = AppLifecycleListener(onHide: _game.pause);
    ref.listenManual(gameProvider, _onChange);
    ref.read(audioServiceProvider).playBackgroundMusic();
  }

  @override
  void dispose() {
    _clock.cancel();
    _cheer.cancel();
    _messageTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  // ── Reactions ─────────────────────────────────────────────

  void _onChange(GameState? before, GameState now) {
    if (!mounted || before == null) return;
    if (now.status == GameStatus.won && before.status != GameStatus.won) {
      Navigator.of(context)
          .pushReplacement(appRoute<void>(context, const WinScreen()));
    } else if (now.status == GameStatus.lost) {
      setState(() => _mood = PenguinMood.crying);
    } else if (before.status == GameStatus.lost) {
      setState(() => _mood = PenguinMood.neutral);
    } else if (now.mistakes > before.mistakes) {
      _say(_oops, PenguinMood.sad);
    } else if (now.hint != null && before.hint == null) {
      _say(_hints, PenguinMood.happy);
    } else if (now.completionTick > before.completionTick) {
      _say(_praise, PenguinMood.happy);
    }
  }

  void _say(List<String> lines, PenguinMood mood) {
    _messageTimer?.cancel();
    setState(() {
      _message = lines[_random.nextInt(lines.length)];
      _mood = mood;
    });
    _messageTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _message = null;
        _mood = PenguinMood.neutral;
      });
    });
  }

  static const _cheers = [
    'You can do it!',
    'I believe in you!',
    'Keep going!',
    "You're doing great!",
    'You got this!',
  ];
  static const _oops = ['Oops!', 'Try again!', 'No worries!', 'It happens!'];
  static const _hints = ["Here's a hint!", 'This might help!', 'Look here!'];
  static const _praise = ['Nice!', 'Great job!', 'Awesome!', 'Well done!'];

  // ── Keyboard ──────────────────────────────────────────────

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final game = ref.read(gameProvider);
    final key = event.logicalKey;
    final keys = HardwareKeyboard.instance;
    final command = keys.isControlPressed || keys.isMetaPressed;

    if (key == LogicalKeyboardKey.escape) {
      if (event is KeyRepeatEvent) return KeyEventResult.handled;
      if (game.hint != null) {
        _game.dismissHint();
      } else if (game.isPlaying) {
        _game.pause();
      } else {
        _leave();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyP && !command) {
      game.isPlaying ? _game.pause() : _game.resume();
      return KeyEventResult.handled;
    }
    if (!game.isPlaying) return KeyEventResult.ignored;

    if (command) {
      if (key == LogicalKeyboardKey.keyY ||
          (key == LogicalKeyboardKey.keyZ && keys.isShiftPressed)) {
        _game.redo();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyZ) {
        _game.undo();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    final digit = _digits[key];
    if (digit != null) {
      if (event is KeyDownEvent) _game.enterNumber(digit);
      return KeyEventResult.handled;
    }
    final VoidCallback? action = switch (key) {
      LogicalKeyboardKey.arrowUp => () => _game.moveSelection(-1, 0),
      LogicalKeyboardKey.arrowDown => () => _game.moveSelection(1, 0),
      LogicalKeyboardKey.arrowLeft => () => _game.moveSelection(0, -1),
      LogicalKeyboardKey.arrowRight => () => _game.moveSelection(0, 1),
      LogicalKeyboardKey.backspace ||
      LogicalKeyboardKey.delete ||
      LogicalKeyboardKey.digit0 ||
      LogicalKeyboardKey.numpad0 =>
        _game.eraseCell,
      LogicalKeyboardKey.keyN => _game.toggleNotesMode,
      LogicalKeyboardKey.keyA => _game.fillNotes,
      LogicalKeyboardKey.keyH => _game.requestHint,
      LogicalKeyboardKey.keyU => _game.undo,
      LogicalKeyboardKey.keyR => _game.redo,
      _ => null,
    };
    if (action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  static final _digits = {
    for (final (i, pair) in [
      (LogicalKeyboardKey.digit1, LogicalKeyboardKey.numpad1),
      (LogicalKeyboardKey.digit2, LogicalKeyboardKey.numpad2),
      (LogicalKeyboardKey.digit3, LogicalKeyboardKey.numpad3),
      (LogicalKeyboardKey.digit4, LogicalKeyboardKey.numpad4),
      (LogicalKeyboardKey.digit5, LogicalKeyboardKey.numpad5),
      (LogicalKeyboardKey.digit6, LogicalKeyboardKey.numpad6),
      (LogicalKeyboardKey.digit7, LogicalKeyboardKey.numpad7),
      (LogicalKeyboardKey.digit8, LogicalKeyboardKey.numpad8),
      (LogicalKeyboardKey.digit9, LogicalKeyboardKey.numpad9),
    ].indexed) ...{pair.$1: i + 1, pair.$2: i + 1},
  };

  void _leave() => Navigator.of(context).pop();

  // ── Layout ────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final puzzle = game.puzzle;
    final title = puzzle.isDailyChallenge
        ? 'Daily · ${puzzle.difficulty.label}'
        : puzzle.difficulty.label;

    return PopScope(
      onPopInvokedWithResult: (_, _) => _game.save(),
      child: GradientScaffold(
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: ConfettiOverlay(
            trigger: game.completionTick,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
                    child: Column(
                      children: [
                        _TopBar(title: title, game: game, onClose: _leave),
                        const SizedBox(height: AppSpacing.xs),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, box) => _body(
                              game,
                              GameLayout.fit(box.maxWidth, box.maxHeight),
                              box,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(GameState game, GameLayout l, BoxConstraints box) {
    final settings = ref.watch(settingsProvider);
    final status = SizedBox(
      height: l.statusHeight,
      child: _StatusBar(
        game: game,
        mistakeLimit: settings.mistakeLimit,
        compact: l.statusHeight < 56,
        mood: _mood,
        message: _message,
      ),
    );
    final board = Stack(
      alignment: Alignment.center,
      children: [
        // Hidden while paused so pausing can't be used to think for free.
        Visibility(
          visible: game.status != GameStatus.paused,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: SudokuGrid(
            game: game,
            settings: settings,
            size: l.board,
            onCellTap: _game.tapCell,
          ),
        ),
        if (game.status == GameStatus.paused)
          _PausedBoard(size: l.board, onResume: _game.resume),
      ],
    );

    final Widget controls;
    final controlsHeight = l.actionsHeight + l.gap + l.padHeight;
    if (game.status == GameStatus.lost) {
      controls = _LostCard(
        onRetry: _game.restart,
        onNew: () => _game.newGame(game.puzzle.difficulty),
      );
    } else if (game.hint != null) {
      controls = Align(
        alignment: Alignment.topCenter,
        child: HintCard(
          hint: game.hint!,
          onApply: _game.applyHint,
          onDismiss: _game.dismissHint,
        ),
      );
    } else {
      final paused = !game.isPlaying;
      controls = Column(
        children: [
          ActionButtons(
            showLabels: l.showLabels,
            items: _actions(game, paused),
          ),
          SizedBox(height: l.gap),
          IgnorePointer(
            ignoring: paused,
            child: Opacity(
              opacity: paused ? 0.4 : 1,
              child: NumberPad(
                columns: l.padColumns,
                keyHeight: l.keyHeight,
                remaining: _remaining(game),
                notesMode: game.notesMode,
                activeDigit: settings.digitFirst ? game.activeDigit : null,
                onTap: _game.tapDigit,
                onErase: _game.eraseCell,
              ),
            ),
          ),
        ],
      );
    }
    final controlsBox = SizedBox(height: controlsHeight, child: controls);

    if (l.sideBySide) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          board,
          const SizedBox(width: AppSpacing.lg),
          SizedBox(
            width: l.panelWidth,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [status, SizedBox(height: l.gap), controlsBox],
            ),
          ),
        ],
      );
    }
    final column = Center(
      child: SizedBox(
        width: l.panelWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [status, Center(child: board), controlsBox],
        ),
      ),
    );
    // Windows too short even for the tightest layout scroll instead of clip.
    final needed = l.controlsHeight + l.board + l.gap;
    if (box.maxHeight >= needed) return column;
    return SingleChildScrollView(
      child: SizedBox(height: needed, child: column),
    );
  }

  List<int> _remaining(GameState game) {
    final left = List.filled(9, 9);
    for (final c in game.puzzle.cells) {
      final v = c.value;
      if (v != null && !c.isError) left[v - 1]--;
    }
    return left;
  }

  List<GameActionItem> _actions(GameState game, bool paused) {
    final i = game.selectedIndex;
    final cell = i == null ? null : game.puzzle.cells[i];
    return [
      GameActionItem(
        icon: Icons.undo_rounded,
        label: 'Undo',
        shortcut: 'U',
        enabled: !paused && game.canUndo,
        onTap: _game.undo,
      ),
      GameActionItem(
        icon: Icons.redo_rounded,
        label: 'Redo',
        shortcut: 'R',
        enabled: !paused && game.canRedo,
        onTap: _game.redo,
      ),
      GameActionItem(
        icon: Icons.backspace_outlined,
        label: 'Erase',
        shortcut: 'Del',
        enabled: !paused &&
            cell != null &&
            !cell.isLocked &&
            (cell.value != null || cell.notes.isNotEmpty),
        onTap: _game.eraseCell,
      ),
      GameActionItem(
        icon: game.notesMode ? Icons.edit_rounded : Icons.edit_outlined,
        label: 'Notes',
        shortcut: 'N',
        enabled: !paused,
        active: game.notesMode,
        onTap: _game.toggleNotesMode,
      ),
      GameActionItem(
        icon: Icons.auto_fix_high_rounded,
        label: 'Fill',
        shortcut: 'A: fill in all notes',
        enabled: !paused,
        onTap: _game.fillNotes,
      ),
      GameActionItem(
        icon: Icons.lightbulb_outline_rounded,
        label: 'Hint',
        shortcut: 'H',
        badge: game.hintsRemaining,
        enabled: !paused && game.hintsRemaining > 0,
        onTap: _game.requestHint,
      ),
    ];
  }
}

class _TopBar extends ConsumerWidget {
  final String title;
  final GameState game;
  final VoidCallback onClose;

  const _TopBar({
    required this.title,
    required this.game,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final showTimer = ref.watch(settingsProvider.select((s) => s.showTimer));
    final notifier = ref.read(gameProvider.notifier);
    final paused = game.status == GameStatus.paused;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Save and leave',
            onTap: onClose,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (showTimer) const _Clock(),
          const SizedBox(width: AppSpacing.sm),
          if (game.isPlaying || paused)
            CircleIconButton(
              icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              tooltip: paused ? 'Resume' : 'Pause',
              onTap: paused ? notifier.resume : notifier.pause,
            ),
        ],
      ),
    );
  }
}

/// Rebuilds alone each second; the board never does.
class _Clock extends ConsumerWidget {
  const _Clock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elapsed = ref.watch(elapsedProvider);
    return ExcludeSemantics(
      child: Text(
        formatClock(elapsed),
        textScaler: TextScaler.noScaling,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final GameState game;
  final int mistakeLimit;
  final bool compact;
  final PenguinMood mood;
  final String? message;

  const _StatusBar({
    required this.game,
    required this.mistakeLimit,
    required this.compact,
    required this.mood,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final progress = game.puzzle.progress;
    return Row(
      children: [
        PenguinFace(
          mood: mood,
          message: message,
          size: compact ? 44 : 60,
          keepMood: game.status == GameStatus.lost,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(
                    '${(progress * 100).floor()}%',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  _Mistakes(count: game.mistakes, limit: mistakeLimit),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: reduceMotion(context)
                      ? Duration.zero
                      : AppDurations.medium,
                  builder: (_, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    semanticsLabel: 'Puzzle progress',
                    backgroundColor: AppTheme.border(b),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Mistakes extends StatelessWidget {
  final int count;
  final int limit;

  const _Mistakes({required this.count, required this.limit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final hearts = limit > 0 && limit <= 5;
    return Semantics(
      label: limit > 0
          ? '$count of $limit mistakes'
          : plural(count, 'mistake'),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hearts)
            for (var i = 0; i < limit; i++)
              Padding(
                padding: const EdgeInsets.only(left: 3),
                child: Icon(
                  i < limit - count
                      ? Icons.favorite_rounded
                      : Icons.heart_broken_outlined,
                  size: 20,
                  color: i < limit - count
                      ? AppTheme.errorNumberColor(b)
                      : AppTheme.textTertiary(b),
                ),
              )
          else
            Text(
              limit > 0 ? '$count/$limit mistakes' : plural(count, 'mistake'),
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary(b),
              ),
            ),
        ],
      ),
    );
  }
}

class _PausedBoard extends StatelessWidget {
  final double size;
  final VoidCallback onResume;

  const _PausedBoard({required this.size, required this.onResume});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppTheme.surface(b),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTheme.border(b)),
        boxShadow: AppShadows.card(b),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            const PenguinLogo(size: 132, animated: true),
            const SizedBox(height: AppSpacing.md),
            Text('Paused', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Your game is saved',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppTheme.textSecondary(b)),
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: onResume,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Resume'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LostCard extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onNew;

  const _LostCard({required this.onRetry, required this.onNew});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                'Out of hearts',
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: AppTheme.errorNumberColor(b)),
              ),
              const SizedBox(height: 2),
              Text('The penguin still believes in you.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: onNew,
                    child: const Text('New puzzle'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ElevatedButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
