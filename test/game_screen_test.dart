import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudokupengupro/models/difficulty.dart';
import 'package:sudokupengupro/models/app_settings.dart';
import 'package:sudokupengupro/models/sudoku_cell.dart';
import 'package:sudokupengupro/models/sudoku_puzzle.dart';
import 'package:sudokupengupro/providers/game_provider.dart';
import 'package:sudokupengupro/providers/settings_provider.dart';
import 'package:sudokupengupro/screens/game_screen.dart';
import 'package:sudokupengupro/screens/settings_screen.dart';
import 'package:sudokupengupro/services/audio_service.dart';
import 'package:sudokupengupro/services/haptics_service.dart';
import 'package:sudokupengupro/services/storage_service.dart';
import 'package:sudokupengupro/theme/app_theme.dart';
import 'package:sudokupengupro/widgets/number_pad.dart';
import 'package:sudokupengupro/widgets/penguin_coach.dart';
import 'package:sudokupengupro/widgets/penguin_logo.dart';
import 'package:sudokupengupro/widgets/sudoku_grid.dart';

class _SilentAudio implements AudioService {
  @override
  Future<void> updateSettings({
    bool? soundEnabled,
    bool? musicEnabled,
    double? soundVolume,
    double? musicVolume,
    MusicTrack? musicTrack,
  }) async {}

  @override
  Future<void> playTap() async {}
  @override
  Future<void> playSuccess() async {}
  @override
  Future<void> playError() async {}
  @override
  Future<void> playWin() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Uses real gameplay methods with a known puzzle and controllable starting state.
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
      storageServiceProvider.overrideWithValue(storage),
      audioServiceProvider.overrideWithValue(_SilentAudio()),
      hapticsServiceProvider.overrideWithValue(
        HapticsService()..setEnabled(false),
      ),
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
  bool dark = false,
  double textScale = 1,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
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
    expect(find.text('Mistakes'), findsOneWidget);
    expect(find.text('Moves'), findsOneWidget);
    expect(find.text('Hints'), findsOneWidget);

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

    await tester.tap(find.text('Hints'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('Row 1, column 3 is 3'));
    expect(_expression(tester), PenguinExpression.thinking);
    expect(_coach(tester).hintsRemaining, 2);
    expect(container.read(gameProvider).puzzle.cells[2].value, 3);

    final hintMessage = _coach(tester).message;
    await tester.pump(const Duration(seconds: 2));
    expect(_coach(tester).message, hintMessage);

    game.toggleNotesMode();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('Pencil in the possibilities'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Hint requests explain selection and protect correct squares', (
    tester,
  ) async {
    final container = await _container();
    addTearDown(container.dispose);
    await _showGame(tester, container);
    final game = container.read(gameProvider.notifier);

    await tester.tap(find.text('Hints'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('Tap an empty square'));
    expect(_coach(tester).hintsRemaining, 3);

    game.selectCell(0);
    await tester.pump();
    await tester.tap(find.text('Hints'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).hintsRemaining, 3);

    game.selectCell(1);
    game.enterNumber(2);
    await tester.pump();
    await tester.tap(find.text('Hints'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_coach(tester).message, contains('already correct'));
    expect(_coach(tester).hintsRemaining, 3);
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
      await tester.tap(find.text('Hints'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_coach(tester).message, contains('No hints left'));
      expect(container.read(gameProvider).moveCount, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'Hint fills an editable cell and undo/redo restores its notes',
    () async {
      final container = await _container();
      addTearDown(container.dispose);
      final game = container.read(gameProvider.notifier);
      game.selectCell(1);
      game.toggleNotesMode();
      game.enterNumber(2);
      game.enterNumber(3);
      game.toggleNotesMode();
      game.useHint();

      var state = container.read(gameProvider);
      expect(state.puzzle.cells[1].value, 2);
      expect(state.puzzle.cells[1].isGiven, isFalse);
      expect(state.puzzle.cells[1].notes, isEmpty);
      expect(state.hintsRemaining, 2);

      game.useHint();
      expect(container.read(gameProvider).hintsRemaining, 2);
      game.undo();
      state = container.read(gameProvider);
      expect(state.puzzle.cells[1].value, isNull);
      expect(state.puzzle.cells[1].notes, {2, 3});
      expect(state.hintsRemaining, 2);
      game.redo();
      expect(container.read(gameProvider).puzzle.cells[1].value, 2);
    },
  );

  test('Hints cannot change a finished game', () async {
    final container = await _container(
      state: GameState(
        puzzle: _puzzle(),
        selectedIndex: 1,
        status: GameStatus.lost,
      ),
    );
    addTearDown(container.dispose);
    container.read(gameProvider.notifier).useHint();
    expect(container.read(gameProvider).hintsRemaining, 3);
    expect(container.read(gameProvider).puzzle.cells[1].value, isNull);
  });

  test('Every selectable background track is bundled', () async {
    for (final track in MusicTrack.values) {
      final data = await rootBundle.load('assets/${track.assetPath}');
      expect(data.lengthInBytes, greaterThan(100000), reason: track.title);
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
        child: MaterialApp(theme: AppTheme.light, home: const SettingsScreen()),
      ),
    );

    expect(find.text('Chill Loop'), findsOneWidget);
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
      tester.widget<SudokuGrid>(find.byType(SudokuGrid)).completedIndices,
      Set<int>.from(List.generate(9, (i) => i)),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Timer pauses in background and resumes without changing speech',
    (tester) async {
      final container = await _container();
      addTearDown(container.dispose);
      await _showGame(tester, container);
      final welcome = _coach(tester).message;
      await tester.pump(const Duration(seconds: 2));
      final elapsed = container.read(gameProvider).elapsedTime;
      expect(elapsed, const Duration(seconds: 2));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(gameProvider).elapsedTime, elapsed);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      expect(
        container.read(gameProvider).elapsedTime,
        const Duration(seconds: 3),
      );
      expect(_coach(tester).message, welcome);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final size in [
    const Size(390, 844),
    const Size(1288, 763),
    const Size(320, 640),
  ]) {
    testWidgets('Game fits $size in light and dark themes', (tester) async {
      final container = await _container();
      addTearDown(container.dispose);
      for (final dark in [false, true]) {
        await _showGame(tester, container, size: size, dark: dark);
        expect(tester.takeException(), isNull);
        final boardRect = tester.getRect(find.byType(SudokuGrid));
        expect(boardRect.width, lessThanOrEqualTo(560));
        expect(boardRect.left, greaterThanOrEqualTo(16));
        expect(boardRect.right, lessThanOrEqualTo(size.width - 16));
        if (size.width > 600) {
          expect(
            tester.getRect(find.byType(NumberPad)).bottom,
            lessThanOrEqualTo(size.height),
          );
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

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
    expect(find.text(_coach(tester).message), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
