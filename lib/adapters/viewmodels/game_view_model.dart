import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/arrow.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/arrow_id.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/position.dart';
import '../../domain/value_objects/score.dart';
import '../facades/game_service_facade.dart';

/// Fases visuales de la partida que la pantalla de juego renderiza.
enum GamePhase { loading, playing, victory, defeat, error }

/// ViewModel MVVM de la pantalla de juego.
///
/// Orquesta la partida a través del [GameServiceFacade] y expone estado
/// observable: fase, tiles, flechas restantes, presupuesto de movimientos y
/// la última flecha bloqueada (para el destello de feedback). Tocar una
/// flecha la dispara; mantenerla pulsada la rota (penitencia: gasta 1
/// movimiento igual que un disparo).
class GameViewModel extends ChangeNotifier {
  final GameServiceFacade _game;
  final Future<void> Function(String)? _playSound;

  /// Cuánto dura el destello de "flecha bloqueada" antes de apagarse.
  final Duration blockedFlashDuration;

  GameViewModel(
    this._game, {
    this._playSound,
    this.blockedFlashDuration = const Duration(milliseconds: 350),
  });

  GameSession? _session;
  GamePhase _phase = GamePhase.loading;
  ArrowId? _blockedArrowId;
  Score? _finalScore;
  Timer? _ticker;
  Timer? _flashTimer;
  bool _disposed = false;

  GameSession? get session => _session;
  GamePhase get phase => _phase;

  /// La flecha cuyo último disparo chocó (para el destello), o null.
  ArrowId? get blockedArrowId => _blockedArrowId;

  Score? get finalScore => _finalScore;
  int get movesUsed => _session?.movesUsed ?? 0;
  int get movesRemaining => _session?.movesRemaining ?? 0;
  int get remainingArrows => _session?.board.remainingArrows ?? 0;
  Duration get elapsed => _session?.elapsed ?? Duration.zero;

  /// Tiles del tablero para renderizar (vacío mientras carga).
  List<Cell> get tiles => _session?.board.cells ?? const [];

  /// Flechas aún en el tablero.
  List<Arrow> get arrows => _session?.board.arrows ?? const [];

  /// Carga el nivel, arranca la partida y el reloj.
  Future<void> loadAndStart(LevelId levelId) async {
    _phase = GamePhase.loading;
    _notify();
    try {
      final session = await _game.loadLevel(levelId);
      _session = session;
      session.begin();
      _phase = GamePhase.playing;
      _startTicker();
    } catch (_) {
      _phase = GamePhase.error;
    }
    _notify();
  }

  /// Dispara la flecha que ocupa [position] (tap del jugador).
  /// Gasta un movimiento salga o choque; ignora taps sobre celdas vacías.
  Future<void> fireAt(Position position) async {
    final session = _session;
    if (session == null || _phase != GamePhase.playing) return;
    final arrow = session.board.arrowAt(position);
    if (arrow == null) return;

    final result = await _game.fire(session, arrow.id);

    if (result.isCleared) {
      unawaited(_playSound?.call('go'));
    } else {
      _flashBlocked(arrow.id);
    }
    await _settleAfterAction(session);
  }

  /// Acción opcional con penitencia: rota la punta de la flecha en [position]
  /// (long-press del jugador). Gasta un movimiento igual que un disparo.
  Future<void> rotateAt(Position position) async {
    final session = _session;
    if (session == null || _phase != GamePhase.playing) return;
    final arrow = session.board.arrowAt(position);
    if (arrow == null) return;

    await _game.rotate(session, arrow.id);
    unawaited(_playSound?.call('rotate'));
    await _settleAfterAction(session);
  }

  /// Tras cada acción, refleja el estado del dominio en la fase visual y
  /// cierra la partida (persistir score / sonidos de fin).
  Future<void> _settleAfterAction(GameSession session) async {
    final state = session.state;
    if (state is VictoryState) {
      _finalScore = session.score;
      _phase = GamePhase.victory;
      _stopTicker();
      // Se espera el submit: el progreso/desbloqueo debe estar persistido
      // antes de navegar a la pantalla de victoria.
      await _game.submitScore(session.level.id, session.score!);
      unawaited(_playSound?.call('win'));
    } else if (state is GameOverState) {
      _phase = GamePhase.defeat;
      _stopTicker();
      unawaited(_playSound?.call('lose'));
    }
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
    // El tiempo solo presiona la puntuación: no hay derrota por timeout.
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
