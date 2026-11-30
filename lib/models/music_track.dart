/// The selectable background tracks. Sources and licenses are recorded in
/// `assets/audio/LICENSES.md`.
enum MusicTrack {
  chillLoop(
    'Chill Loop',
    'Alex McCulloch',
    'Soft lo-fi beats',
    'chill_loopable.mp3',
  ),
  calmLoop('Calm Loop', 'wipics', 'Relaxed ambient synth', 'calm_loop.mp3'),
  overworld(
    'Overworld',
    'Another Page Studio',
    'Light and minimal',
    'overworld.mp3',
  ),
  magicPuzzle(
    'Magic Puzzle',
    'MintoDog',
    'Playful puzzle orchestra',
    'magic_puzzle.mp3',
  ),
  exploration(
    'Exploration',
    'Cleyton Kauffman',
    'Atmospheric piano and synth',
    'exploration.mp3',
  );

  final String title;
  final String artist;
  final String description;
  final String _file;

  const MusicTrack(this.title, this.artist, this.description, this._file);

  String get assetPath => 'audio/$_file';

  static MusicTrack fromName(Object? name) =>
      values.asNameMap()[name] ?? chillLoop;
}
