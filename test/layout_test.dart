import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudokupengupro/models/difficulty.dart';
import 'package:sudokupengupro/models/game_stats.dart';
import 'package:sudokupengupro/providers/game_provider.dart';
import 'package:sudokupengupro/providers/settings_provider.dart';
import 'package:sudokupengupro/providers/stats_provider.dart';
import 'package:sudokupengupro/screens/app_shell.dart';
import 'package:sudokupengupro/screens/game_screen.dart';
import 'package:sudokupengupro/screens/onboarding_screen.dart';
import 'package:sudokupengupro/screens/win_screen.dart';
import 'package:sudokupengupro/services/storage_service.dart';
import 'package:sudokupengupro/theme/app_palette.dart';
import 'package:sudokupengupro/theme/app_theme.dart';
import 'package:sudokupengupro/widgets/hint_card.dart';
import 'package:sudokupengupro/widgets/number_pad.dart';
import 'package:sudokupengupro/widgets/sudoku_grid.dart';

import 'helpers.dart';

const sizes = {
  'small phone': Size(320, 568),
  'phone': Size(375, 812),
  'large phone': Size(430, 932),
  'phone landscape': Size(844, 390),
  'small phone landscape': Size(568, 320),
  'foldable': Size(673, 841),
  'tablet': Size(768, 1024),
  'tablet landscape': Size(1024, 768),
  'desktop': Size(1440, 900),
  'large desktop': Size(2560, 1440),
  'short desktop window': Size(1200, 480),
};

void main() {
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    container = ProviderContainer(overrides: testOverrides(storage));
    container.read(gameProvider.notifier).startPuzzle(samplePuzzle());
  });

  Future<void> show(
    WidgetTester tester,
    Widget page,
    Size size, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.build(brightness, AppPalette.glacier),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: page,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
  }

  void playSomeGames() {
    for (final (i, d) in [...Difficulty.values, ...Difficulty.values].indexed) {
      container.read(statsProvider.notifier).addGameStats(GameStats(
            difficulty: d,
            timeElapsed: Duration(seconds: 200 + i * 140),
            mistakes: i % 3,
            hintsUsed: i % 2,
            completedAt: DateTime.now().subtract(Duration(days: i)),
            isDailyChallenge: i.isEven,
          ));
    }
  }

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('$name: board and pad fully on screen, square, not overlapping',
        (tester) async {
      await show(tester, const GameScreen(), size);
      expect(tester.takeException(), isNull);
      final screen = Offset.zero & size;
      final board = tester.getRect(find.byType(SudokuGrid));
      final pad = tester.getRect(find.byType(NumberPad));
      for (final r in [board, pad]) {
        expect(screen.contains(r.topLeft), isTrue, reason: '$r');
        expect(screen.contains(r.bottomRight - const Offset(1, 1)), isTrue,
            reason: '$r');
      }
      expect(board.overlaps(pad), isFalse);
      expect(board.width, moreOrLessEquals(board.height, epsilon: 0.5));
      expect(board.width, greaterThan(225));

      // Hint, pause and loss states must fit too.
      final game = container.read(gameProvider.notifier);
      game.requestHint();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HintCard), findsOneWidget);
      game.pause();
      await tester.pump(const Duration(milliseconds: 300));
      game.resume();
      for (var k = 0; k < 3; k++) {
        final cell = container
            .read(gameProvider)
            .puzzle
            .cells
            .firstWhere((c) => c.isEmpty);
        game.selectCell(cell.index);
        game.enterNumber(samplePuzzle().solutionAt(cell.index) % 9 + 1);
      }
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Try again'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    for (final scale in [1.0, 1.6]) {
      testWidgets('$name: every tab fits at ${scale}x text', (tester) async {
        playSomeGames();
        await show(tester, const AppShell(), size,
            textScale: scale, brightness: Brightness.dark);
        for (final tab in ['Daily', 'Stats', 'Settings', 'Play']) {
          await tester.tap(find.text(tab).last);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull, reason: tab);
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('$name: onboarding and win screen fit', (tester) async {
      await show(tester, const OnboardingScreen(), size, textScale: 1.3);
      expect(tester.takeException(), isNull);
      for (final c in container.read(gameProvider).puzzle.cells) {
        if (!c.isEmpty) continue;
        final game = container.read(gameProvider.notifier);
        game.selectCell(c.index);
        game.enterNumber(samplePuzzle().solutionAt(c.index));
      }
      await tester.pumpWidget(const SizedBox());
      await show(tester, const WinScreen(), size, textScale: 1.3);
      expect(find.text('Puzzle solved!'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('closing a game disposes cleanly (used to throw)',
      (tester) async {
    await show(tester, const GameScreen(), const Size(375, 812));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('the keyboard can play', (tester) async {
    await show(tester, const GameScreen(), const Size(1440, 900));
    GameState state() => container.read(gameProvider);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(state().selectedIndex, 40);
    final empty = state().puzzle.cells.firstWhere((c) => c.isEmpty).index;
    container.read(gameProvider.notifier).selectCell(empty);
    final v = state().puzzle.solutionAt(empty);
    await tester.sendKeyEvent(
        LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + v));
    expect(state().puzzle.cells[empty].value, v);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyU);
    expect(state().puzzle.cells[empty].value, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    expect(state().notesMode, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    expect(state().status, GameStatus.paused);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('finishing the board opens the win screen', (tester) async {
    await show(tester, const GameScreen(), const Size(375, 812));
    final game = container.read(gameProvider.notifier);
    for (final c in container.read(gameProvider).puzzle.cells) {
      if (!c.isEmpty) continue;
      game.selectCell(c.index);
      game.enterNumber(samplePuzzle().solutionAt(c.index));
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Puzzle solved!'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the share text carries only the result', (tester) async {
    final s = GameStats(
      difficulty: Difficulty.hard,
      timeElapsed: const Duration(minutes: 4, seconds: 5),
      mistakes: 1,
      hintsUsed: 0,
      completedAt: DateTime.now(),
    );
    expect(shareText(s), contains('a Hard puzzle in 4:05 (1 mistake, 0 hints)'));
  });

  testWidgets('settings persist', (tester) async {
    await container
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(palette: AppPalette.berry));
    final loaded = container.read(storageServiceProvider).loadSettings();
    expect(loaded.palette, AppPalette.berry);
  });
}
