import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../domain/entities/arrow.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/arrow_id.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/position.dart';
import '../../domain/value_objects/score.dart';
import '../facades/game_service_facade.dart';

/// Fases visuales de la partida que la pantalla de juego renderiza.
enum GamePhase { loading, playing, replaying, victory, defeat, error }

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
  final Future<void> Function(String)? _playHaptic;

  /// Cuánto dura el destello de "flecha bloqueada" antes de apagarse.
  final Duration blockedFlashDuration;

  /// Duración del vuelo de cada flecha en el replay de victoria.
  final Duration replayArrowDuration;

  GameViewModel(
    this._game, {
    this._playSound,
    this._playHaptic,
    this.blockedFlashDuration = const Duration(milliseconds: 350),
    this.replayArrowDuration = const Duration(milliseconds: 380),
  });

  GameSession? _session;
  GamePhase _phase = GamePhase.loading;
  ArrowId? _blockedArrowId;
  Score? _finalScore;
  Timer? _ticker;
  Timer? _flashTimer;
  bool _disposed = false;

  /// Historial de flechas despejadas, en el orden en que salieron
  /// (alimenta el replay coreografiado de la victoria).
  final List<Arrow> _clearHistory = [];

  /// Flecha actualmente en vuelo (salida en vivo o replay) y su progreso
  /// 0..1 a lo largo de su propio cuerpo (animación oruga).
  Arrow? _flyingArrow;
  double _flightProgress = 0;

  /// Cola del replay de victoria: flechas re-pobladas que aún no vuelan.
  List<Arrow> _replayQueue = const [];
  bool _skipReplay = false;

  GameSession? get session => _session;
  GamePhase get phase => _phase;

  /// La flecha cuyo último disparo chocó (para el destello), o null.
  ArrowId? get blockedArrowId => _blockedArrowId;

  Score? get finalScore => _finalScore;

  /// Despejes en orden de ejecución (solo lectura, para replay/depuración).
  List<Arrow> get clearHistory => List.unmodifiable(_clearHistory);

  Arrow? get flyingArrow => _flyingArrow;
  double get flightProgress => _flightProgress;

  /// Flechas a renderizar como estáticas: durante el replay, el tablero
  /// re-poblado con las que aún no han volado; en juego normal, las del board.
  List<Arrow> get displayArrows => _phase == GamePhase.replaying
      ? List.unmodifiable(_replayQueue)
      : arrows;
  int get movesUsed => _session?.movesUsed ?? 0;
  int get movesRemaining => _session?.movesRemaining ?? 0;
  int get remainingArrows => _phase == GamePhase.replaying
      ? _replayQueue.length + (_flyingArrow != null ? 1 : 0)
      : _session?.board.remainingArrows ?? 0;
  Duration get elapsed => _session?.elapsed ?? Duration.zero;

  /// El tablero concreto 2D. Este ViewModel es de niveles planos; el board de
  /// una [GameSession] es un [PlayableBoard], y para el juego plano siempre es
  /// un [Board] (el cubo tendrá su propio ViewModel).
  Board? get _board => _session?.board as Board?;

  /// Tiles del tablero para renderizar (vacío mientras carga).
  List<Cell> get tiles => _board?.cells ?? const [];

  /// Flechas aún en el tablero.
  List<Arrow> get arrows => _board?.arrows ?? const [];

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
    final arrow = (session.board as Board).arrowAt(position);
    if (arrow == null) return;

    final result = await _game.fire(session, arrow.id);

    if (result.isCleared) {
      _clearHistory.add(arrow);
      // La flecha salió: suena el "whoosh" del disparo (mismo sonido audible
      // que el replay de victoria), no el acento casi inaudible de 'excite'.
      unawaited(_playSound?.call('go'));
      unawaited(_playHaptic?.call('light'));
      // La salida se ve: la flecha se desliza por su propio cuerpo (oruga).
      await _animateFlight(arrow, replayArrowDuration);
    } else {
      _flashBlocked(arrow.id);
      unawaited(_playSound?.call('blocked'));
      unawaited(_playHaptic?.call('error'));
    }
    await _settleAfterAction(session);
  }

  /// Acción opcional con penitencia: rota la punta de la flecha en [position]
  /// (long-press del jugador). Gasta un movimiento igual que un disparo.
  Future<void> rotateAt(Position position) async {
    final session = _session;
    if (session == null || _phase != GamePhase.playing) return;
    final arrow = (session.board as Board).arrowAt(position);
    if (arrow == null) return;

    await _game.rotate(session, arrow.id);
    unawaited(_playSound?.call('rotate'));
    unawaited(_playHaptic?.call('selection'));
    await _settleAfterAction(session);
  }

  /// Tras cada acción, refleja el estado del dominio en la fase visual y
  /// cierra la partida (persistir score / replay / sonidos de fin).
  Future<void> _settleAfterAction(GameSession session) async {
    final state = session.state;
    if (state is VictoryState) {
      _finalScore = session.score;
      _stopTicker();
      // Se espera el submit: el progreso/desbloqueo debe estar persistido
      // antes de navegar a la pantalla de victoria.
      await _game.submitScore(session.level.id, session.score!);
      await _playVictoryReplay();
      _phase = GamePhase.victory;
      unawaited(_playSound?.call('win'));
      unawaited(_playHaptic?.call('success'));
    } else if (state is GameOverState) {
      _phase = GamePhase.defeat;
      _stopTicker();
      unawaited(_playSound?.call('lose'));
      unawaited(_playHaptic?.call('error'));
    }
    _notify();
  }

  /// Replay coreografiado de la victoria: el tablero se RE-PUEBLA con todas
  /// las flechas jugadas y luego cada una vuela secuencialmente, en el orden
  /// en que el jugador las despejó, acelerando progresivamente el ritmo.
  /// [skipReplay] lo salta en cualquier momento.
  Future<void> _playVictoryReplay() async {
    if (_clearHistory.isEmpty) return;

    _phase = GamePhase.replaying;
    _skipReplay = false;
    _replayQueue = List.of(_clearHistory);
    _notify();

    // Arranca pausado y acelera: con muchos movimientos no se hace eterno.
    var stepMs = (replayArrowDuration.inMilliseconds * 1.15).round();
    while (_replayQueue.isNotEmpty && !_skipReplay && !_disposed) {
      final arrow = _replayQueue.removeAt(0);
      unawaited(_playSound?.call('go'));
      await _animateFlight(arrow, Duration(milliseconds: stepMs));
      stepMs = (stepMs * 0.88).round().clamp(140, 10000);
    }

    _replayQueue = const [];
    _flyingArrow = null;
    _flightProgress = 0;
  }

  /// Salta el replay de victoria y pasa directo a la pantalla de Victoria.
  void skipReplay() => _skipReplay = true;

  /// Anima la flecha deslizándose por su propio cuerpo (progreso 0..1 con
  /// easing suave); el painter la sigue con path-following.
  Future<void> _animateFlight(Arrow arrow, Duration duration) async {
    const frames = 20;
    _flyingArrow = arrow;
    for (var frame = 1; frame <= frames; frame++) {
      if (_disposed) return;
      if (_skipReplay && _phase == GamePhase.replaying) break;
      _flightProgress = Curves.easeInOut.transform(frame / frames);
      _notify();
      await Future<void>.delayed(duration ~/ frames);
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
