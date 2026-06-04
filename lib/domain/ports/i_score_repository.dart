import '../value_objects/level_id.dart';
import '../value_objects/score.dart';

/// Port for storing and querying scores, including the per-level leaderboard.
/// Use cases depend on this abstraction; local and remote (backend) adapters
/// implement it.
abstract interface class IScoreRepository {
  /// Persist a [score] achieved on [levelId].
  Future<void> save(LevelId levelId, Score score);

  /// The best score recorded for [levelId], or `null` if none yet.
  Future<Score?> best(LevelId levelId);

  /// Top scores for [levelId], ranked best first.
  Future<List<Score>> leaderboard(LevelId levelId, {int limit = 10});
}
