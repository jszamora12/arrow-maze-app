import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/cell.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/cell_id.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';
import '../../domain/value_objects/traversal.dart';
import '../facades/game_service_facade.dart';

/// Fases visuales de la partida que la pantalla de juego renderiza.
enum GamePhase { loading, playing, resolving, victory, defeat, error }

/// ViewModel MVVM de la pantalla de juego.
///
/// Orquesta la partida a través del [GameServiceFacade] (nunca toca el
/// dominio directamente para mutar; solo lee para renderizar) y expone
/// estado observable: fase, celda del personaje, camino recorrido, contadores.
class GameViewModel extends ChangeNotifier {
  final GameServiceFacade _game;
  final Future<void> Function(String)? _playSound;
  final Duration stepDelay;

  GameViewModel(
    this._game, {
    this._playSound,
    this.stepDelay = const Duration(milliseconds: 220),
  });

  GameSession? _session;
  GamePhase _phase = GamePhase.loading;
  CellId? _playerCellId;
  List<CellId> _trail = const [];
  Score? _finalScore;
  PathOutcome? _lastOutcome;
  Timer? _ticker;
  bool _disposed = false;

  GameSession? get session => _session;
  GamePhase get phase => _phase;
  CellId? get playerCellId => _playerCellId;
  List<CellId> get trail => _trail;
  Score? get finalScore => _finalScore;
  PathOutcome? get lastOutcome => _lastOutcome;
  int get moveCount => _session?.moveCount ?? 0;
  Duration get elapsed => _session?.elapsed ?? Duration.zero;

  /// Segundos restantes en niveles con límite, o null si no hay límite.
  int? get remainingSeconds {
    final limit = _session?.level.config.timeLimit;
    if (limit == null) return null;
    final left = limit - elapsed;
    return left.isNegative ? 0 : left.inSeconds;
  }

  /// Carga el nivel, arranca la partida y el reloj.
  Future<void> loadAndStart(LevelId levelId) async {
    _phase = GamePhase.loading;
    _notify();
    try {
      final session = await _game.loadLevel(levelId);
      _session = session;
      session.begin();
      _playerCellId = session.board.startCellId;
      _trail = [session.board.startCellId];
      _phase = GamePhase.playing;
      _startTicker();
    } catch (_) {
      _phase = GamePhase.error;
    }
    _notify();
  }

  /// Rota la celda tocada (solo si es interactiva y se está jugando).
  Future<void> rotate(CellId cellId) async {
    final session = _session;
    if (session == null || _phase != GamePhase.playing) return;
    if (!session.board.cellById(cellId).isInteractive) return;

    await _game.rotate(session, cellId);
    unawaited(_playSound?.call('rotate'));
    _notify();
  }

  /// Lanza el recorrido: anima el camino y cierra con victoria o derrota.
  Future<void> go() async {
    final session = _session;
    if (session == null || _phase != GamePhase.playing) return;

    _phase = GamePhase.resolving;
    _notify();
    unawaited(_playSound?.call('go'));

    final path = await _game.resolvePath(session);
    _lastOutcome = path.outcome;

    for (final cellId in path.path) {
      _playerCellId = cellId;
      _trail = path.path.sublist(0, path.path.indexOf(cellId) + 1);
      _notify();
      await Future<void>.delayed(stepDelay);
    }

    final score = await _game.checkVictory(session, path);
    _stopTicker();

    if (score != null) {
      _finalScore = score;
      await _game.submitScore(session.level.id, score);
      _phase = GamePhase.victory;
      unawaited(_playSound?.call('win'));
    } else {
      _phase = GamePhase.defeat;
      unawaited(_playSound?.call('lose'));
    }
    _notify();
  }

  /// Celdas del tablero para renderizar (vacío mientras carga).
  List<Cell> get cells => _session?.board.cells ?? const [];

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final session = _session;
      if (session == null) return;
      session.tick(const Duration(seconds: 1));

      // Derrota por tiempo agotado en niveles cronometrados.
      final limit = session.level.config.timeLimit;
      if (limit != null &&
          session.elapsed >= limit &&
          session.state is PlayingState) {
        session.lose();
        _phase = GamePhase.defeat;
        _stopTicker();
        unawaited(_playSound?.call('lose'));
      }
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
    super.dispose();
  }
}
