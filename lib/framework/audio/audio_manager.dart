import 'package:audioplayers/audioplayers.dart';

/// Efectos de sonido del juego y su archivo esperado en `assets/audio/`.
enum GameSound {
  rotate('rotate.mp3'),
  go('go.mp3'),
  win('win.mp3'),
  lose('lose.mp3');

  final String file;
  const GameSound(this.file);
}

/// **Singleton** (GoF): punto único de reproducción de efectos de sonido.
///
/// Los archivos esperados están documentados en `assets/audio/README.md`;
/// si faltan (placeholders de desarrollo) o el plugin no está disponible
/// (tests), [play] falla en silencio: el audio nunca rompe la partida.
class AudioManager {
  AudioManager._();

  static final AudioManager instance = AudioManager._();

  /// Apagado global (ajustes del usuario y tests).
  bool enabled = true;

  AudioPlayer? _player;

  Future<void> play(GameSound sound) async {
    if (!enabled) return;
    try {
      _player ??= AudioPlayer();
      await _player!.play(AssetSource('audio/${sound.file}'));
    } catch (_) {
      // Asset ausente o plugin no disponible: silencio deliberado.
    }
  }
}
