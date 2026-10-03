# Sudoku Pengu Pro - Audio Assets

Five selectable CC0 background tracks are bundled with the app:

- `chill_loopable.mp3`
- `calm_loop.mp3`
- `overworld.mp3`
- `magic_puzzle.mp3`
- `exploration.mp3`

Their authors, source pages, and license details are recorded in `LICENSES.md`.
The player paths are defined by `MusicTrack` in `lib/models/app_settings.dart`.


## Optional sound effects still needed

- `tap.mp3` - soft number-entry tap
- `success.mp3` - gentle row, column, or box completion chime
- `error.mp3` - muted invalid-entry tone
- `win.mp3` - short celebration

`AudioService` catches missing sound-effect files so they do not prevent the app
from running.
