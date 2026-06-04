import '../value_objects/difficulty.dart';
import '../value_objects/level_config.dart';
import '../value_objects/score.dart';

/// **Strategy**: el algoritmo intercambiable que convierte una partida terminada
/// en un [Score]. Cambiar la estrategia (por nivel, por modo de juego, o en tiempo
/// de ejecución vía `ScoringService`) modifica cómo se otorgan los puntos sin
/// tocar las entidades ni los casos de uso que solicitan la puntuación.
abstract class ScoringStrategy {
  /// Calcula la puntuación dada la configuración del nivel, los movimientos
  /// realizados, el tiempo transcurrido y la dificultad.
  Score score({
    required LevelConfig config,
    required int moves,
    required Duration elapsed,
    required Difficulty difficulty,
  });
}

/// Estrategia predeterminada requerida por el enunciado: puntúa según número de
/// movimientos y tiempo usado. Parte de [LevelConfig.basePoints], resta una
/// penalización por cada movimiento sobre el par y por cada segundo transcurrido,
/// pone el mínimo en cero, luego escala por el multiplicador de dificultad.
class MovesAndTimeScoringStrategy implements ScoringStrategy {
  /// Puntos descontados por cada movimiento que supere el par del nivel.
  final int penaltyPerExtraMove;

  /// Puntos descontados por cada segundo transcurrido.
  final int penaltyPerSecond;

  const MovesAndTimeScoringStrategy({
    this.penaltyPerExtraMove = 50,
    this.penaltyPerSecond = 5,
  });

  @override
  Score score({
    required LevelConfig config,
    required int moves,
    required Duration elapsed,
    required Difficulty difficulty,
  }) {
    // Movimientos que superan el par (nunca negativo).
    final extraMoves = (moves - config.parMoves).clamp(0, 1 << 30);

    // Puntos brutos antes de escalar por dificultad.
    final raw = config.basePoints -
        extraMoves * penaltyPerExtraMove -
        elapsed.inSeconds * penaltyPerSecond;

    // Piso en cero: el jugador nunca puede quedar con puntos negativos.
    final floored = raw < 0 ? 0 : raw;

    final points = (floored * difficulty.scoreMultiplier).round();
    return Score(points: points, moves: moves, time: elapsed);
  }
}

/// Estrategia alternativa que premia la velocidad ante todo e ignora los
/// movimientos — incluida para demostrar que el algoritmo es intercambiable.
class TimeAttackScoringStrategy implements ScoringStrategy {
  /// Puntos descontados por cada segundo transcurrido.
  final int penaltyPerSecond;

  const TimeAttackScoringStrategy({this.penaltyPerSecond = 10});

  @override
  Score score({
    required LevelConfig config,
    required int moves,
    required Duration elapsed,
    required Difficulty difficulty,
  }) {
    final raw = config.basePoints - elapsed.inSeconds * penaltyPerSecond;
    final floored = raw < 0 ? 0 : raw;
    final points = (floored * difficulty.scoreMultiplier).round();
    return Score(points: points, moves: moves, time: elapsed);
  }
}
