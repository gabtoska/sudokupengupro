import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudokupengupro/models/app_settings.dart';
import 'package:sudokupengupro/models/difficulty.dart';
import 'package:sudokupengupro/models/music_track.dart';
import 'package:sudokupengupro/models/sudoku_cell.dart';
import 'package:sudokupengupro/models/sudoku_puzzle.dart';
import 'package:sudokupengupro/providers/game_provider.dart';
import 'package:sudokupengupro/providers/settings_provider.dart';
import 'package:sudokupengupro/screens/game_screen.dart';
import 'package:sudokupengupro/screens/settings_screen.dart';
import 'package:sudokupengupro/services/storage_service.dart';
import 'package:sudokupengupro/theme/app_theme.dart';
import 'package:sudokupengupro/widgets/penguin_coach.dart';
import 'package:sudokupengupro/widgets/penguin_logo.dart';

import 'helpers.dart';

/// Uses real gameplay methods with a known puzzle and controllable start.
class _TestGameNotifier extends GameNotifier {
  final GameState initialState;
  _TestGameNotifier(this.initialState);

  @override
  GameState build() {
    super.build();
    return initialState;
  }
}

SudokuPuzzle _puzzle({bool nearlyCompleteRow = false}) {
  final solution = List.generate(
    9,
    (r) => List.generate(9, (c) => (r * 3 + r ~/ 3 + c) % 9 + 1),
  );
  return SudokuPuzzle(
    difficulty: Difficulty.easy,
    createdAt: DateTime(2026, 1, 1),
    solution: solution,
    cells: List.generate(
      81,
      (i) => SudokuCell(
        row: i ~/ 9,
        col: i % 9,
        givenValue: i == 0 || (nearlyCompleteRow && i < 8)
            ? solution[i ~/ 9][i % 9]
            : null,
      ),
    ),
  );
}

Future<ProviderContainer> _container({GameState? state}) async {
  final storage = StorageService();
  await storage.init();
  return ProviderContainer(
    overrides: [
      ...testOverrides(storage),
      gameProvider.overrideWith(
        () => _TestGameNotifier(state ?? GameState(puzzle: _puzzle())),
      ),
    ],
  );
}

Future<void> _showGame(
  WidgetTester tester,
  ProviderContainer container, {
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducedMotion,
          ),
          child: child!,
        ),
        home: const GameScreen(),
      ),
    ),
  );
  await tester.pump();
}

PenguinCoach _coach(WidgetTester tester) =>
    tester.widget<PenguinCoach>(find.byType(PenguinCoach));

PenguinExpression _expression(WidgetTester tester) =>
    tester.widget<PenguinLogo>(find.byType(PenguinLogo).first).expression;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Pengu reacts to real moves, errors, hints, and notes', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    await _showGame(tester, container);
    final game = container.read(gameProvider.notifier);

    expect(_coach(tester).message, contains("I'm cheering for you"));
    expect(_expression(tester), PenguinExpression.neutral);

    game.selectCell(1);
    game.enterNumber(2);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).mood, PenguinMood.celebrating);
    expect(_expression(tester), PenguinExpression.happy);
    expect(_coach(tester).moveCount, 1);

    game.selectCell(2);
    game.enterNumber(1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('A little wobble is okay'));
    expect(_expression(tester), PenguinExpression.sad);
    expect(_coach(tester).mistakes, 1);

    // The hint explains first and only fills the square when asked to.
    await tester.tap(find.text('Hint'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains("Let's look at this together"));
    expect(_expression(tester), PenguinExpression.thinking);
    expect(container.read(gameProvider).hintsRemaining, 2);
    expect(container.read(gameProvider).puzzle.cells[2].value, 1);

    await tester.tap(find.text('Place 3'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('Row 1, column 3 is 3'));
    expect(_expression(tester), PenguinExpression.thinking);
    expect(container.read(gameProvider).puzzle.cells[2].value, 3);

    final hintMessage = _coach(tester).message;
    await tester.pump(const Duration(seconds: 2));
    expect(_coach(tester).message, hintMessage);

    game.toggleNotesMode();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('Pencil in the possibilities'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'An exhausted hint gives encouragement without changing the game',
    (tester) async {
      final container = await _container(
        state: GameState(puzzle: _puzzle(), hintsRemaining: 0),
      );
      addTearDown(container.dispose);
      await _showGame(tester, container);
      await tester.tap(find.text('Hint'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_coach(tester).message, contains('No hints left'));
      expect(container.read(gameProvider).hint, isNull);
      expect(container.read(gameProvider).moveCount, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test('Undo and redo of a hint restore the notes it replaced', () async {
    final container = await _container();
    addTearDown(container.dispose);
    final game = container.read(gameProvider.notifier);
    game.requestHint();
    final hint = container.read(gameProvider).hint!;
    game.dismissHint();
    game.selectCell(hint.cell);
    game.toggleNotesMode();
    game.enterNumber(2);
    game.enterNumber(3);
    game.toggleNotesMode();
    game.requestHint();
    expect(container.read(gameProvider).hint!.cell, hint.cell);
    game.applyHint();

    SudokuCell cell() => container.read(gameProvider).puzzle.cells[hint.cell];
    expect(cell().value, hint.value);
    expect(cell().isGiven, isFalse);
    expect(cell().notes, isEmpty);
    final left = container.read(gameProvider).hintsRemaining;

    game.undo();
    expect(cell().value, isNull);
    expect(cell().notes, {2, 3});
    expect(container.read(gameProvider).hintsRemaining, left);
    game.redo();
    expect(cell().value, hint.value);
  });

  test('Hints cannot change a finished game', () async {
    final container = await _container(
      state: GameState(
        puzzle: _puzzle(),
        selectedIndex: 1,
        status: GameStatus.lost,
      ),
    );
    addTearDown(container.dispose);
    container.read(gameProvider.notifier).requestHint();
    expect(container.read(gameProvider).hintsRemaining, 3);
    expect(container.read(gameProvider).puzzle.cells[1].value, isNull);
  });

  test('Every selectable background track is bundled', () async {
    for (final track in MusicTrack.values) {
      final data = await rootBundle.load('assets/${track.assetPath}');
      expect(data.lengthInBytes, greaterThan(100000), reason: track.title);
    }
    expect(await rootBundle.load('assets/audio/LICENSES.md'), isNotNull);
  });

  test('Every sound effect is bundled', () async {
    for (final name in ['tap', 'success', 'error', 'win']) {
      final data = await rootBundle.load('assets/audio/$name.wav');
      expect(data.lengthInBytes, greaterThan(1000), reason: name);
    }
  });

  test('Selected music track survives settings serialization', () {
    const settings = AppSettings(musicTrack: MusicTrack.magicPuzzle);
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.musicTrack, MusicTrack.magicPuzzle);
    expect(
      AppSettings.fromJson(<String, dynamic>{}).musicTrack,
      MusicTrack.chillLoop,
    );
  });

  testWidgets('User can choose a background track in Settings', (tester) async {
    final container = await _container();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );

    expect(find.text('Chill Loop'), findsOneWidget);
    await tester.ensureVisible(find.text('Chill Loop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chill Loop'));
    await tester.pumpAndSettle();
    for (final track in MusicTrack.values) {
      expect(find.text(track.title), findsWidgets);
    }

    await tester.tap(find.text('Calm Loop'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).musicTrack, MusicTrack.calmLoop);
    expect(find.text('Calm Loop'), findsOneWidget);
  });

  testWidgets('Completed rows highlight their cells and Pengu celebrates', (
    tester,
  ) async {
    final container = await _container(
      state: GameState(puzzle: _puzzle(nearlyCompleteRow: true)),
    );
    addTearDown(container.dispose);
    await _showGame(tester, container);
    final game = container.read(gameProvider.notifier);
    game.selectCell(8);
    game.enterNumber(9);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('whole group complete'));
    expect(
      container.read(gameProvider).completedCells,
      Set<int>.from(List.generate(9, (i) => i)),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Leaving the app pauses the clock without changing speech', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    await _showGame(tester, container);
    final welcome = _coach(tester).message;
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(elapsedProvider), const Duration(seconds: 2));

    void state(AppLifecycleState s) =>
        tester.binding.handleAppLifecycleStateChanged(s);
    state(AppLifecycleState.inactive);
    state(AppLifecycleState.hidden);
    state(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 3));
    expect(container.read(elapsedProvider), const Duration(seconds: 2));
    state(AppLifecycleState.hidden);
    state(AppLifecycleState.inactive);
    state(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));

    // The board stays covered until the player chooses to resume.
    expect(container.read(gameProvider).status, GameStatus.paused);
    expect(container.read(elapsedProvider), const Duration(seconds: 2));
    await tester.tap(find.text('Resume'));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(elapsedProvider), const Duration(seconds: 3));
    expect(_coach(tester).message, welcome);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Trying again after a loss gets a fresh start', (tester) async {
    final container = await _container();
    addTearDown(container.dispose);
    await _showGame(tester, container);
    final game = container.read(gameProvider.notifier);
    for (final (cell, value) in [(1, 9), (2, 8), (3, 7)]) {
      game.selectCell(cell);
      game.enterNumber(value);
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('Every puzzle is practice'));
    expect(_expression(tester), PenguinExpression.sad);
    game.restart();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('A fresh start'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Large text and reduced motion keep the coach readable', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    await _showGame(
      tester,
      container,
      size: const Size(320, 640),
      textScale: 2,
      reducedMotion: true,
    );
    expect(tester.takeException(), isNull);
    final message = find.text(_coach(tester).message);
    expect(message, findsOneWidget);
    // Shown whole: nothing pushes past the panel.
    final panel = tester.getRect(find.byType(PenguinCoach));
    final text = tester.getRect(message);
    expect(text.bottom, lessThanOrEqualTo(panel.bottom));
    expect(text.right, lessThanOrEqualTo(panel.right));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
