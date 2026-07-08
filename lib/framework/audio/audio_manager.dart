import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Efectos de sonido del juego y su archivo esperado en `assets/audio/`.
enum GameSound {
  rotate('rotate.mp3'),
  go('go.mp3'),
  blocked('blocked.mp3'),
  excite('excite.mp3'),
  win('win.mp3'),
  lose('lose.mp3');

  final String file;
  const GameSound(this.file);
}

/// Archivo del tema musical que suena en bucle durante toda la partida.
const String _themeFile = 'theme.mp3';

/// **Singleton** (GoF): punto único de reproducción de audio del juego.
///
/// Cada efecto corto vive en su propio [AudioPool] precargado (varios players
/// por sonido): los SFX pueden solaparse entre sí y con la música sin
/// cortarse, y el primer disparo no paga la latencia de carga del asset.
/// La música usa un player dedicado en bucle.
///
/// Los archivos esperados están documentados en `assets/audio/README.md`;
/// si falta un asset o el plugin no está disponible (tests), la operación
/// falla en silencio (con aviso en consola solo en debug): el audio nunca
/// rompe la partida.
class AudioManager {
  AudioManager._();

  static final AudioManager instance = AudioManager._();

  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  final Map<GameSound, AudioPool> _pools = {};
  AudioPlayer? _musicPlayer;

  /// Canal de efectos (go, rotate, blocked, excite, win, lose).
  set sfxEnabled(bool value) => _sfxEnabled = value;
  bool get sfxEnabled => _sfxEnabled;

  /// Canal de música (theme en bucle). Al activar retoma el tema;
  /// al desactivar lo detiene.
  set musicEnabled(bool value) {
    _musicEnabled = value;
    if (value) {
      unawaited(playTheme());
    } else {
      unawaited(_musicPlayer?.stop());
    }
  }

  bool get musicEnabled => _musicEnabled;

  /// Precarga un pool por efecto (llamar una vez al arrancar la app).
  /// Cada sonido faltante se reporta en debug y simplemente no sonará.
  Future<void> preload() async {
    for (final sound in GameSound.values) {
      await _createPool(sound);
    }
  }

  Future<AudioPool?> _createPool(GameSound sound) async {
    if (_pools.containsKey(sound)) return _pools[sound];
    try {
      final pool = await AudioPool.create(
        source: AssetSource('audio/${sound.file}'),
        minPlayers: 1,
        maxPlayers: 3,
      );
      _pools[sound] = pool;
      return pool;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[Audio] no se pudo precargar ${sound.file}: $error');
      }
      return null;
    }
  }

  Future<void> play(GameSound sound) async {
    if (!_sfxEnabled) return;
    try {
      final pool = _pools[sound] ?? await _createPool(sound);
      await pool?.start();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[Audio] no se pudo reproducir ${sound.file}: $error');
      }
    }
  }

  /// Reproduce el tema principal en bucle. No hace nada si ya está sonando
  /// o si el audio está desactivado; seguro de llamar repetidas veces.
  Future<void> playTheme() async {
    if (!_musicEnabled) return;
    try {
      _musicPlayer ??= AudioPlayer();
      if (_musicPlayer!.state == PlayerState.playing) return;
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.play(AssetSource('audio/$_themeFile'));
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[Audio] no se pudo reproducir el tema: $error');
      }
    }
  }
}
