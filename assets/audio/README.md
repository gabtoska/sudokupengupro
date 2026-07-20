# Sudoku Pengu Pro - Audio Assets

Place the following royalty-free audio files in this directory:

## Required Files

1. **tap.mp3** — Soft, short click/tap sound (~50ms) for number entry
2. **success.mp3** — Gentle chime (~300ms) when a row/column/box is completed
3. **error.mp3** — Soft, muted error tone (~200ms) for invalid entries (not harsh)
4. **win.mp3** — Celebratory success fanfare (~2s) when the puzzle is solved
5. **background_loop.mp3** — Calm lo-fi ambient loop (~30-60s, seamless loop) for background music

## Sourcing

- **Freesound.org** — Search for "soft click", "chime", "error tone", "celebration", "lo-fi loop"
- **Pixabay Music** — Royalty-free background loops
- **Generate with Tone.js / Web Audio API** — Create simple tones programmatically

## Format

- MP3 format, 128kbps or higher
- Mono or stereo
- Normalized volume (avoid clipping)

Until real audio files are added, the app will gracefully handle missing files
(AudioService catches exceptions and logs to debug console).
