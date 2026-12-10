import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sound effects available in `android/app/src/main/res/raw`.
enum Sfx { click, exit, blocked, hint, complete, gameOver, star, undo }

/// Plays bundled sounds through a tiny platform channel (Android SoundPool
/// for effects, MediaPlayer for the music loop). No third-party audio
/// package, no network: every sound is an asset inside the APK.
class AudioService {
  AudioService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('arrowpuzzle/audio');

  final MethodChannel _channel;
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _musicWanted = false;
  bool _appInForeground = true;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;

  void configure({required bool sound, required bool music}) {
    _soundEnabled = sound;
    _musicEnabled = music;
    _syncMusic();
  }

  void play(Sfx sfx) {
    if (!_soundEnabled) return;
    _invoke('play', sfx.name);
  }

  /// Background music should play on menus and in game.
  void startMusic() {
    _musicWanted = true;
    _syncMusic();
  }

  void stopMusic() {
    _musicWanted = false;
    _syncMusic();
  }

  /// Pauses music while the app is in the background.
  void onAppLifecycle({required bool foreground}) {
    _appInForeground = foreground;
    _syncMusic();
  }

  void _syncMusic() {
    final shouldPlay = _musicEnabled && _musicWanted && _appInForeground;
    _invoke(shouldPlay ? 'musicStart' : 'musicPause');
  }

  void dispose() => _invoke('release');

  Future<void> _invoke(String method, [Object? args]) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on MissingPluginException {
      // Tests and non-Android platforms: audio is silently unavailable.
    } on PlatformException catch (e) {
      debugPrint('Audio error: $e');
    }
  }
}
