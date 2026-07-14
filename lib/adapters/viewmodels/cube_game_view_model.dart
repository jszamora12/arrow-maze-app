import 'dart:async';

import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/foundation.dart';

import '../../domain/cube/cube_arrow.dart';
import '../../domain/cube/cube_firing_service.dart';
import '../../domain/cube/face_coord.dart';
import '../../domain/cube/surface_board.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/value_objects/arrow_id.dart';

/// ViewModel MVVM del cubo jugable.
///
/// Coordina una [GameSession] cuyo tablero es una [SurfaceBoard], disparando con
/// la física de superficie ([CubeFiringService]). Reutiliza el ciclo de vida y
/// el presupuesto de movimientos de la sesión 2D — la misma sesión sirve para
/// ambas geometrías gracias a la costura `PlayableBoard`/`FiringService`.
///
/// Expone además el estado de la cámara (rotación y zoom) que la pantalla usa
/// para orientar el cubo.
class CubeGameViewModel extends ChangeNotifier {
  final GameSession _session;
  final CubeFiringService _firing;

  /// Cuánto dura el destello de "flecha bloqueada".
  final Duration blockedFlashDuration;

  /// Cuánto dura la animación de despegue de una flecha despejada.
  final Duration flightDuration;

  final double _initialRotX;
  final double _initialRotY;

  double _rotX;
  double _rotY;
  double _zoom = 1.0;
  ArrowId? _blockedArrowId;
  CubeArrow? _flyingArrow;
  double _flightProgress = 0;
  Timer? _flashTimer;
  bool _disposed = false;

  CubeGameViewModel(
    this._session, {
    this._firing = const CubeFiringService(),
    double initialRotX = -0.5,
    double initialRotY = 0.6,
    this.blockedFlashDuration = const Duration(milliseconds: 350),
    this.flightDuration = const Duration(milliseconds: 320),
  })  : _rotX = initialRotX,
        _rotY = initialRotY,
        _initialRotX = initialRotX,
        _initialRotY = initialRotY {
    _session.begin();
  }

  SurfaceBoard get board => _session.board as SurfaceBoard;

  int get remainingArrows => _session.board.remainingArrows;
  int get movesUsed => _session.movesUsed;
  int get movesRemaining => _session.movesRemaining;
  bool get isCleared => _session.board.isCleared;
  bool get isOutOfMoves => _session.isOutOfMoves;

  double get rotX => _rotX;
  double get rotY => _rotY;
  double get zoom => _zoom;
  ArrowId? get blockedArrowId => _blockedArrowId;

  /// La flecha que se está despejando (en vuelo), o `null`.
  CubeArrow? get flyingArrow => _flyingArrow;

  /// Progreso 0→1 del despegue de [flyingArrow].
  double get flightProgress => _flightProgress;

  bool get _isBusy => _flyingArrow != null;

  /// Dispara la flecha que ocupa [cell] (tap del jugador). Ignora celdas vacías;
  /// gasta un movimiento salga o choque (invariante de la sesión).
  Future<void> fireAt(FaceCoord cell) async {
    if (_isBusy || isCleared || isOutOfMoves) return;
    final arrow = board.arrowAt(cell);
    if (arrow == null) return;

    final result = _session.fire(arrow.id, _firing);
    if (result.isCleared) {
      // La flecha ya se retiró del tablero; se anima su despegue por separado.
      await _animateFlight(arrow);
    } else {
      _flashBlocked(arrow.id);
    }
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

  /// Rota el cubo por un arrastre de [dx], [dy] píxeles.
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

  /// Devuelve la cámara a su orientación y zoom iniciales.
  void resetView() {
    _rotX = _initialRotX;
    _rotY = _initialRotY;
    _zoom = 1.0;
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

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _flashTimer?.cancel();
    super.dispose();
  }
}
