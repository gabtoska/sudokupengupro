# Audio

## Sound effects

Synthesized by `tool/generate_sounds.dart`, so they contain no third-party
audio. To change one, edit the script and run:

    dart run tool/generate_sounds.dart

| File | Used for |
|---|---|
| tap.wav | Entering a number or note |
| success.wav | Finishing a row, column or box |
| error.wav | A wrong number |
| win.wav | Solving the puzzle |

## Background music

Five selectable CC0 tracks: `chill_loopable.mp3`, `calm_loop.mp3`,
`overworld.mp3`, `magic_puzzle.mp3` and `exploration.mp3`.

Their authors, source pages and license details are recorded in `LICENSES.md`.
The player paths are defined in `lib/models/music_track.dart`.
