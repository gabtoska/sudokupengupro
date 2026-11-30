<div align="center">

<img src="web/icons/Icon-192.png" width="96" alt="Sudoku Pingu Pro app icon">

# Sudoku Pingu Pro

A modern, accessible Sudoku game with a penguin coach, built with Flutter.

[![Flutter 3.44+](https://img.shields.io/badge/Flutter-3.44%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart 3.12+](https://img.shields.io/badge/Dart-3.12%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State: Riverpod](https://img.shields.io/badge/state-Riverpod-5C6BC0)](https://riverpod.dev)

[Features](#features) · [Getting started](#getting-started) · [Architecture](#architecture) · [Testing](#testing) · [Credits](#credits)

</div>

<p align="center">
  <img src="docs/screenshots/home.png" width="24%" alt="Home screen with a game in progress, a daily streak and four difficulty levels">
  <img src="docs/screenshots/game.png" width="24%" alt="A game with pencil notes, the penguin coach and the number pad">
  <img src="docs/screenshots/hint.png" width="24%" alt="A hint explaining the next move, with the relevant cells highlighted">
  <img src="docs/screenshots/stats.png" width="24%" alt="Statistics in the dark Aurora theme, with a solve time chart">
</p>

<p align="center">
  <img src="docs/screenshots/desktop-game.png" width="97%" alt="The game on a desktop window, with the board beside the controls">
</p>

## Features

**Play**

- Four difficulty levels, each puzzle checked to have exactly one solution
- Hints that explain the next move and highlight the cells that justify it
- Pencil notes, one-tap note filling, and automatic note cleanup
- Cell-first or digit-first input, with undo and redo for the whole session
- Pause and automatic saving of the board, time, mistakes, and hints

**Progress**

- A daily challenge with a calendar, streaks, and playable past days
- Solve time and activity charts, win rate, and best times
- Twelve achievements and shareable results

**Design**

- A layout computed from the window, so the board and controls always fit
- Light, dark, and system themes with five color palettes
- A penguin coach that reacts to every move
- Sound effects and five selectable background tracks

**Accessibility**

- Every palette tested against WCAG AA contrast
- Full keyboard play, focus indicators, and screen reader labels
- Reduced motion support, and errors never shown by color alone

There are no accounts, ads, or analytics, and all progress stays on the device. The web build downloads Flutter's renderer from Google's CDN by default.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) 3.44 or later (includes Dart 3.12)
- A browser, or the toolchain for the platform you want to build

### Run

```sh
git clone https://github.com/gabtoska/sudokupengupro.git
cd sudokupengupro
flutter pub get
flutter run -d chrome
```

On Windows, enable Developer Mode before building the desktop app. Flutter needs it to link plugins.

### Build

```sh
flutter build web
```

The output is written to `build/web` and can be hosted on any static file server.

### Platform status

| Platform | Status |
|---|---|
| Web | Built and checked in the browser |
| Android, iOS | Project included, not yet verified |
| Windows, macOS, Linux | Project included, not yet verified |

## Keyboard controls

| Key | Action |
|---|---|
| <kbd>1</kbd>–<kbd>9</kbd> | Enter a number |
| Arrow keys | Move the selection |
| <kbd>Del</kbd> or <kbd>Backspace</kbd> | Erase |
| <kbd>N</kbd> | Toggle notes |
| <kbd>A</kbd> | Fill in all notes |
| <kbd>H</kbd> | Hint |
| <kbd>U</kbd> / <kbd>R</kbd> | Undo / redo |
| <kbd>P</kbd> | Pause or resume |
| <kbd>Esc</kbd> | Close the hint, then pause, then leave |

## Architecture

The code separates game logic from state and interface, so the rules can be tested without rendering a screen.

```text
lib/
├── logic/       Generator, solver, hint engine, streaks, achievements
├── models/      Immutable game, puzzle, settings and statistics data
├── providers/   Riverpod state: game, settings, statistics
├── services/    Audio, haptics and local storage
├── screens/     Home, daily, stats, settings, game, win, onboarding
├── theme/       Palettes, design tokens and layout rules
├── utils/       Formatting helpers
└── widgets/     Board, number pad, coach, charts and shared controls
```

Design decisions worth knowing:

- **Undo stores snapshots.** Each step keeps the cells before and after, so undoing can never leave a cell half-changed.
- **One state update per move.** A move and its outcome are published together, so the interface never reacts to a partial result.
- **The clock is separate state.** It ticks every second without rebuilding the board.
- **Layout follows the window, not the device.** [`game_layout.dart`](lib/screens/game_layout.dart) sizes every part of the game screen from the space available.

### Built with

| Package | Purpose |
|---|---|
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | State management |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Local storage |
| [fl_chart](https://pub.dev/packages/fl_chart) | Charts |
| [animations](https://pub.dev/packages/animations), [flutter_animate](https://pub.dev/packages/flutter_animate) | Transitions and entrances |
| [audioplayers](https://pub.dev/packages/audioplayers) | Sound and music |
| [confetti](https://pub.dev/packages/confetti) | Celebrations |
| [share_plus](https://pub.dev/packages/share_plus) | Sharing results |
| [intl](https://pub.dev/packages/intl) | Date formatting |

## Testing

```sh
flutter analyze
flutter test
```

The suite covers:

- **Game logic:** entries, undo, hints at every difficulty, saving, streaks
- **Contrast:** every palette in light and dark against WCAG AA
- **Layout:** every main screen at eleven window sizes, from 320×568 to 2560×1440
- **Interaction:** keyboard play, coach reactions, pausing, and settings

Sound effects are generated from code. To rebuild them:

```sh
dart run tool/generate_sounds.dart
```

## Credits

- **Music:** Alex McCulloch, wipics, Another Page Studio, MintoDog, and Cleyton Kauffman, all released under CC0. Sources are listed in [assets/audio/LICENSES.md](assets/audio/LICENSES.md).
- **Typeface:** [Inter](https://rsms.me/inter/) by Rasmus Andersson, under the SIL Open Font License.

## License

No license has been chosen for this project yet, so all rights are reserved by the author. The third-party assets above keep their own licenses.
