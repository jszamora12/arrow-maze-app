/// Stable identity of a [Level] aggregate.
///
/// Added beyond the CLAUDE.md proposal for the same DDD reason as [CellId]:
/// levels are entities persisted and referenced across the app and the backend
/// (progress, leaderboard keyed by level), so they need an explicit identity.
class LevelId {
  final String value;

  const LevelId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is LevelId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'LevelId($value)';
}
