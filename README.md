# Sudoku Pengu Pro

A modern, clean Sudoku game for iOS built with Flutter. Features a friendly penguin mascot, four difficulty levels, daily challenges, notes mode, hints, undo/redo, stats tracking, and a polished light/dark theme.

## Getting Started

### Prerequisites
- Flutter SDK >= 3.19.0
- Dart >= 3.3.0
- Xcode (for iOS builds)
- Android Studio (for Android builds)

### Install & Run

```bash
flutter pub get
flutter run
```

### iOS Setup

1. Open `ios/Runner.xcworkspace` in Xcode
2. Set your development team in Signing & Capabilities
3. Set the Bundle Identifier to your own
4. Add app icon images to `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (generate from the penguin logo)
5. Run with `flutter run -d ios` or from Xcode

### Audio Assets

Place royalty-free audio files in `assets/audio/`:
- `tap.mp3`, `success.mp3`, `error.mp3`, `win.mp3`, `background_loop.mp3`

See `assets/audio/README.md` for details. The app runs without these files (errors are caught gracefully).

## Architecture

- **State Management:** Riverpod 2.x (Notifier pattern)
- **Theme:** Material 3, google_fonts (Poppins), light/dark toggle
- **Storage:** SharedPreferences for settings, game state, and stats
- **Audio:** audioplayers package
- **Penguin Logo:** CustomPainter widget (no external asset dependency)

## Project Structure

```
lib/
  main.dart
  models/          # Data models (Difficulty, SudokuCell, SudokuPuzzle, etc.)
  logic/           # Sudoku solver, generator, validator
  services/        # Audio, storage, haptics services
  providers/       # Riverpod providers (game, settings, stats)
  widgets/         # Reusable UI (grid, cell, number pad, penguin, etc.)
  screens/         # Full screens (home, game, settings, stats, win, onboarding)
  theme/           # Colors and theme definitions
```

## Features

- 4 difficulty levels (Easy, Medium, Hard, Expert) with unique-solution guarantee
- Daily challenge mode with streaks
- Notes/pencil mode for candidates
- Undo/redo, erase, limited hints
- Timer, move counter, mistake counter
- Auto-save and resume
- Stats screen with best times and streaks
- Onboarding flow (skippable, first launch only)
- Haptic feedback, sound effects, optional background music
- Light/dark theme toggle
- Accessibility: VoiceOver labels, color contrast, adjustable text size
- Confetti celebration on puzzle completion
