import 'package:audioplayers/audioplayers.dart';

/// Sound effect identifiers mapped to bundled WAV assets.
enum GameSound {
  tap('sounds/tap.wav'),
  tick('sounds/tick.wav'),
  reveal('sounds/reveal.wav'),
  imposterReveal('sounds/imposter_reveal.wav'),
  vote('sounds/vote.wav'),
  victory('sounds/victory.wav'),
  defeat('sounds/defeat.wav');

  const GameSound(this.assetPath);
  final String assetPath;
}

/// Abstraction over audio playback so ViewModels remain testable without plugins.
abstract class AudioService {
  Future<void> playEffect(GameSound sound);
  Future<void> setSoundEnabled(bool enabled);
  Future<void> setMusicEnabled(bool enabled);
  Future<void> dispose();
}

/// [Audioplayers]-backed sound and ambient loop service.
class AudioplayersAudioService implements AudioService {
  AudioplayersAudioService() {
    _musicPlayer = AudioPlayer();
    _effectPlayer = AudioPlayer();
  }

  late final AudioPlayer _musicPlayer;
  late final AudioPlayer _effectPlayer;
  bool _soundEnabled = true;
  bool _musicEnabled = false;
  bool _isMusicPlaying = false;

  @override
  Future<void> playEffect(GameSound sound) async {
    if (!_soundEnabled) {
      return;
    }
    try {
      await _effectPlayer.stop();
      await _effectPlayer.play(AssetSource(sound.assetPath), volume: 0.75);
    } catch (_) {
      // Ignore audio errors on headless/unsupported platforms during playback.
    }
  }

  @override
  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
  }

  @override
  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    try {
      if (_musicEnabled && !_isMusicPlaying) {
        await _musicPlayer.setReleaseMode(ReleaseMode.loop);
        await _musicPlayer.play(
          AssetSource('sounds/ambient_loop.wav'),
          volume: 0.25,
        );
        _isMusicPlaying = true;
      } else if (!_musicEnabled && _isMusicPlaying) {
        await _musicPlayer.stop();
        _isMusicPlaying = false;
      }
    } catch (_) {
      _isMusicPlaying = false;
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _effectPlayer.dispose();
      await _musicPlayer.dispose();
    } catch (_) {}
  }
}

/// Safe no-op [AudioService] for widget and unit tests.
class NoopAudioService implements AudioService {
  @override
  Future<void> playEffect(GameSound sound) async {}

  @override
  Future<void> setSoundEnabled(bool enabled) async {}

  @override
  Future<void> setMusicEnabled(bool enabled) async {}

  @override
  Future<void> dispose() async {}
}
