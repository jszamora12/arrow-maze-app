import '../value_objects/difficulty.dart';
import '../value_objects/level_config.dart';
import '../value_objects/score.dart';
import 'scoring_strategy.dart';

/// Servicio de dominio que puntúa una partida terminada.
/// Es el **contexto del patrón Strategy**: mantiene una [ScoringStrategy] y le
/// delega el cálculo, permitiendo elegir el algoritmo en la construcción o
/// cambiarlo en tiempo de ejecución mediante [strategy]. Se mantiene separado de
/// las entidades (SRP) y depende solo de la abstracción de la estrategia (DIP).
class ScoringService {
  /// La estrategia activa; reasignar para cambiar el algoritmo de puntuación en
  /// tiempo de ejecución.
  ScoringStrategy strategy;

  ScoringService(this.strategy);

  /// Calcula la puntuación de la partida terminada delegando a [strategy].
  Score calculate({
    required LevelConfig config,
    required int moves,
    required Duration elapsed,
    required Difficulty difficulty,
  }) =>
      strategy.score(
        config: config,
        moves: moves,
        elapsed: elapsed,
        difficulty: difficulty,
      );
}
