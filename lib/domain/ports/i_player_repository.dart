import '../value_objects/level_id.dart';

/// Port for the player's progress: which levels have been completed (and thus
/// which are unlocked). Distinct from [IScoreRepository] by responsibility —
/// progress/unlocking vs. points/leaderboard (SRP). Implementations may persist
/// locally and/or sync with the backend.
abstract interface class IPlayerRepository {
  /// The ids of every level the player has completed.
  Future<Set<LevelId>> completedLevels();

  /// Record [id] as completed.
  Future<void> markCompleted(LevelId id);
}
