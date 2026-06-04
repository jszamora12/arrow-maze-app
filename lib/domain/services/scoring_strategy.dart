import '../value_objects/difficulty.dart';
import '../value_objects/level_config.dart';
import '../value_objects/score.dart';

/// **Strategy**: the interchangeable algorithm that turns a finished run into a
/// [Score]. Swapping the strategy (per level, per game mode, or at runtime via
/// `ScoringService`) changes how points are awarded without touching the
/// entities or use cases that request a score.
abstract class ScoringStrategy {
  Score score({
    required LevelConfig config,
    required int moves,
    required Duration elapsed,
    required Difficulty difficulty,
  });
}

/// Default strategy required by the enunciado: score from number of moves and
/// time used. Start from [LevelConfig.basePoints], subtract a penalty for every
/// move over par and for every second elapsed, floor at zero, then scale by the
/// difficulty multiplier.
class MovesAndTimeScoringStrategy implements ScoringStrategy {
  final int penaltyPerExtraMove;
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
    final extraMoves = (moves - config.parMoves).clamp(0, 1 << 30);
    final raw = config.basePoints -
        extraMoves * penaltyPerExtraMove -
        elapsed.inSeconds * penaltyPerSecond;
    final floored = raw < 0 ? 0 : raw;
    final points = (floored * difficulty.scoreMultiplier).round();
    return Score(points: points, moves: moves, time: elapsed);
  }
}

/// Alternative strategy that rewards speed above all and ignores move count —
/// included to demonstrate that the algorithm is interchangeable.
class TimeAttackScoringStrategy implements ScoringStrategy {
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
