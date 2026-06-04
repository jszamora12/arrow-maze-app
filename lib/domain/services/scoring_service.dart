import '../value_objects/difficulty.dart';
import '../value_objects/level_config.dart';
import '../value_objects/score.dart';
import 'scoring_strategy.dart';

/// Domain service that scores a finished run. It is the **Strategy** context:
/// it holds a [ScoringStrategy] and delegates the calculation to it, allowing
/// the algorithm to be chosen at construction or swapped at runtime via
/// [strategy]. Kept separate from the entities (SRP) and depending only on the
/// strategy abstraction (DIP).
class ScoringService {
  /// The active strategy; reassign to swap the scoring algorithm at runtime.
  ScoringStrategy strategy;

  ScoringService(this.strategy);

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
