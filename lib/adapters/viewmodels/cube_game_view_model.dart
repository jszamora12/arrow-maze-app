import 'dart:async';

import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/foundation.dart';

import '../../domain/cube/cube_arrow.dart';
import '../../domain/cube/face_coord.dart';
import '../../domain/cube/surface_board.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/arrow_id.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';
import '../facades/game_service_facade.dart';

/// Fases visuales de una partida en el cubo.
enum CubeGamePhase { loading, playing, victory, defeat, error }

/// ViewModel MVVM de la pantalla de juego 3D.
///
/// Es el gemelo de `GameViewModel` para la superficie del cubo: orquesta la
/// partida a través del mismo [GameServiceFacade] (así comparte carga, disparo,
/// cierre de victoria/derrota y envío de puntuación con el juego 2D), y añade el
/// estado de la cámara (rotación y zoom) y la animación de despegue de la flecha
/// despejada. El disparo elige la física de superficie automáticamente (el
/// comando la selecciona por el tipo de tablero).
class CubeGameViewModel extends ChangeNotifier {
  final GameServiceFacade _game;
  final Future<void> Function(String)? _playSound;
  final Future<void> Function(String)? _playHaptic;

  final Duration blockedFlashDuration;
  final Duration flightDuration;

  static const _initialRotX = -0.5;
  static const _initialRotY = 0.6;

  GameSession? _session;
  CubeGamePhase _phase = CubeGamePhase.loading;
  Score? _finalScore;
  Timer? _ticker;
  Timer? _flashTimer;
  ArrowId? _blockedArrowId;
  CubeArrow? _flyingArrow;
  double _flightProgress = 0;
  double _rotX = _initialRotX;
  double _rotY = _initialRotY;
  double _zoom = 1.0;
  bool _disposed = false;

  CubeGameViewModel(
    this._game, {
    this._playSound,
    this._playHaptic,
    this.blockedFlashDuration = const Duration(milliseconds: 350),
    this.flightDuration = const Duration(milliseconds: 320),
  });

  GameSession? get session => _session;
  CubeGamePhase get phase => _phase;
  Score? get finalScore => _finalScore;

  SurfaceBoard? get board => _session?.board as SurfaceBoard?;

  int get remainingArrows => _session?.board.remainingArrows ?? 0;
  int get movesRemaining => _session?.movesRemaining ?? 0;
  Duration get elapsed => _session?.elapsed ?? Duration.zero;

  double get rotX => _rotX;
  double get rotY => _rotY;
  double get zoom => _zoom;
  ArrowId? get blockedArrowId => _blockedArrowId;
  CubeArrow? get flyingArrow => _flyingArrow;
  double get flightProgress => _flightProgress;

  bool get _isBusy => _flyingArrow != null;

  /// Carga el nivel, arranca la partida y el reloj.
  Future<void> loadAndStart(LevelId levelId) async {
    _phase = CubeGamePhase.loading;
    _notify();
    try {
      final session = await _game.loadLevel(levelId);
      _session = session;
      session.begin();
      _phase = CubeGamePhase.playing;
      _startTicker();
    } catch (_) {
      _phase = CubeGamePhase.error;
    }
    _notify();
  }

  /// Dispara la flecha que ocupa [cell] (tap del jugador).
  Future<void> fireAt(FaceCoord cell) async {
    final session = _session;
    if (session == null || _phase != CubeGamePhase.playing || _isBusy) return;
    final arrow = board!.arrowAt(cell);
    if (arrow == null) return;

    final result = await _game.fire(session, arrow.id);
    if (result.isCleared) {
      // "Whoosh" audible del disparo (consistente con el modo 2D).
      unawaited(_playSound?.call('go'));
      unawaited(_playHaptic?.call('light'));
      await _animateFlight(arrow);
    } else {
      _flashBlocked(arrow.id);
      unawaited(_playSound?.call('blocked'));
      unawaited(_playHaptic?.call('error'));
    }
    await _settleAfterAction(session);
  }

  /// Refleja el estado del dominio (que el caso de uso ya cerró) en la fase
  /// visual y persiste la puntuación al ganar.
  Future<void> _settleAfterAction(GameSession session) async {
    final state = session.state;
    if (state is VictoryState) {
      _finalScore = session.score;
      _stopTicker();
      await _game.submitScore(session.level.id, session.score!);
      _phase = CubeGamePhase.victory;
      unawaited(_playSound?.call('win'));
      unawaited(_playHaptic?.call('success'));
    } else if (state is GameOverState) {
      _phase = CubeGamePhase.defeat;
      _stopTicker();
      unawaited(_playSound?.call('lose'));
      unawaited(_playHaptic?.call('error'));
    }
    _notify();
  }

  void rotateBy(double dx, double dy) {
    _rotY += dx * 0.01;
    _rotX -= dy * 0.01;
    _notify();
  }

  void zoomIn() => _setZoom(_zoom * 1.2);
  void zoomOut() => _setZoom(_zoom / 1.2);
  void _setZoom(double value) {
    _zoom = value.clamp(0.6, 2.5);
    _notify();
  }

  void resetView() {
    _rotX = _initialRotX;
    _rotY = _initialRotY;
    _zoom = 1.0;
    _notify();
  }

  Future<void> _animateFlight(CubeArrow arrow) async {
    _flyingArrow = arrow;
    const frames = 16;
    for (var frame = 1; frame <= frames; frame++) {
      if (_disposed) return;
      _flightProgress = Curves.easeIn.transform(frame / frames);
      _notify();
      await Future<void>.delayed(flightDuration ~/ frames);
    }
    _flyingArrow = null;
    _flightProgress = 0;
    _notify();
  }

  void _flashBlocked(ArrowId id) {
    _blockedArrowId = id;
    _flashTimer?.cancel();
    _flashTimer = Timer(blockedFlashDuration, () {
      _blockedArrowId = null;
      _notify();
    });
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _session?.tick(const Duration(seconds: 1));
      _notify();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTicker();
    _flashTimer?.cancel();
    super.dispose();
  }
}
