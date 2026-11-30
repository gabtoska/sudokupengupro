// Synthesizes every sound in assets/audio, so the app ships no third-party
// audio. Run from the project root: dart run tool/generate_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const rate = 22050;

double hz(int midi) => 440.0 * pow(2, (midi - 69) / 12);

Float64List silence(double seconds) => Float64List((seconds * rate).round());

/// Adds a soft bell-like note at [at] seconds. Wraps past the end when [loop].
void note(Float64List out, double at, int midi, double length,
    {double gain = 0.3, double attack = 0.005, bool loop = false}) {
  final f = hz(midi);
  final start = (at * rate).round();
  final n = (length * rate).round();
  for (var i = 0; i < n; i++) {
    var k = start + i;
    if (k >= out.length) {
      if (!loop) return;
      k %= out.length;
    }
    final t = i / rate;
    final rise = min(1.0, t / attack);
    final fall = pow(1 - i / n, 2.2);
    final w = 2 * pi * f * t;
    out[k] += gain * rise * fall * (sin(w) + 0.22 * sin(2 * w) * exp(-6 * t));
  }
}

/// A sustained pad that fades in and out, for the music loop.
void pad(Float64List out, double at, int midi, double length, double gain) {
  final f = hz(midi);
  final start = (at * rate).round();
  final n = (length * rate).round();
  for (var i = 0; i < n; i++) {
    final t = i / rate;
    final swell = pow(sin(pi * i / n), 1.2);
    out[(start + i) % out.length] += gain *
        swell *
        (sin(2 * pi * f * t) + 0.6 * sin(2 * pi * f * 1.003 * t));
  }
}

void save(String name, Float64List samples) {
  final data = ByteData(44 + samples.length * 2);
  void tag(int at, String s) {
    for (var i = 0; i < 4; i++) {
      data.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  tag(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    // Soft limiter instead of hard clipping.
    final v = samples[i] / (1 + samples[i].abs() * 0.3);
    data.setInt16(44 + i * 2, (v.clamp(-1.0, 1.0) * 32000).round(),
        Endian.little);
  }
  final file = File('assets/audio/$name.wav')
    ..writeAsBytesSync(data.buffer.asUint8List());
  stdout.writeln('${file.path}  ${file.lengthSync() ~/ 1024} KB');
}

void main() {
  final tap = silence(0.07);
  note(tap, 0, 84, 0.07, gain: 0.28, attack: 0.002);
  save('tap', tap);

  final success = silence(0.55);
  note(success, 0, 76, 0.35, gain: 0.26);
  note(success, 0.09, 81, 0.45, gain: 0.26);
  save('success', success);

  final error = silence(0.28);
  note(error, 0, 55, 0.16, gain: 0.34);
  note(error, 0.09, 51, 0.19, gain: 0.34);
  save('error', error);

  final win = silence(2.2);
  for (final (i, n) in [72, 76, 79, 84].indexed) {
    note(win, i * 0.13, n, 0.8, gain: 0.24);
  }
  for (final n in [72, 76, 79, 88]) {
    note(win, 0.6, n, 1.6, gain: 0.15);
  }
  save('win', win);

  // Four slow chords of four seconds, wrapping so the loop has no seam.
  final loop = silence(16);
  final chords = [
    [48, 55, 59, 64],
    [45, 52, 55, 60],
    [41, 48, 52, 57],
    [43, 50, 53, 59],
  ];
  final random = Random(4);
  for (final (c, chord) in chords.indexed) {
    for (final n in chord) {
      pad(loop, c * 4.0, n, 6, 0.05);
    }
    for (var k = 0; k < 3; k++) {
      note(loop, c * 4 + k * 1.25 + 0.4, chord[1 + random.nextInt(3)] + 12, 2.4,
          gain: 0.07, attack: 0.02, loop: true);
    }
  }
  save('background_loop', loop);
}
