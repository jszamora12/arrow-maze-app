import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Efectos de sonido del juego y su archivo esperado en `assets/audio/`.
enum GameSound {
  rotate('rotate.mp3'),
  go('go.mp3'),
  blocked('blocked.mp3'),
  win('win.mp3'),
  lose('lose.mp3');

  final String file;
  const GameSound(this.file);
}

/// Archivo del tema musical que suena en bucle durante toda la partida.
const String _themeFile = 'theme.mp3';

/// **Singleton** (GoF): punto único de reproducción de audio del juego.
///
/// Los archivos esperados están documentados en `assets/audio/README.md`;
/// si faltan (placeholders de desarrollo) o el plugin no está disponible
/// (tests/web sin gesto del usuario), toda operación falla en silencio: el
/// audio nunca rompe la partida.
///
/// Usa dos reproductores separados (efectos y música) para que un efecto
/// puntual (rotar, victoria) no corte ni reinicie el tema de fondo en bucle.
class AudioManager {
  AudioManager._();

  static final AudioManager instance = AudioManager._();

  bool _enabled = true;
  AudioPlayer? _effectsPlayer;
  AudioPlayer? _musicPlayer;

  /// Activa o desactiva todo el audio. Al activar retoma el tema principal;
  /// al desactivar lo detiene. Ligado al ajuste único de sonido (no hay
  /// toggle separado de música vs. efectos).
  set enabled(bool value) {
    _enabled = value;
    if (value) {
      unawaited(playTheme());
    } else {
      unawaited(_musicPlayer?.stop());
    }
  }

  bool get enabled => _enabled;

  Future<void> play(GameSound sound) async {
    if (!_enabled) return;
    try {
      _effectsPlayer ??= AudioPlayer();
      await _effectsPlayer!.play(AssetSource('audio/${sound.file}'));
    } catch (_) {
      // Asset ausente o plugin no disponible: silencio deliberado.
    }
  }

  /// Reproduce el tema principal en bucle. No hace nada si ya está sonando
  /// o si el audio está desactivado; seguro de llamar repetidas veces.
  Future<void> playTheme() async {
    if (!_enabled) return;
    try {
      _musicPlayer ??= AudioPlayer();
      if (_musicPlayer!.state == PlayerState.playing) return;
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.play(AssetSource('audio/$_themeFile'));
    } catch (_) {
      // Asset ausente o plugin no disponible: silencio deliberado.
    }
  }
}
