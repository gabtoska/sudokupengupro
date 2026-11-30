# Audio

Every sound here is synthesized by `tool/generate_sounds.dart`, so the app
contains no third-party audio. To change a sound, edit the script and run:

    dart run tool/generate_sounds.dart

| File | Used for |
|---|---|
| tap.wav | Entering a number or note |
| success.wav | Finishing a row, column or box |
| error.wav | A wrong number |
| win.wav | Solving the puzzle |
| background_loop.wav | Optional ambient music |
