/// Tuning parameters of a level that drive scoring and win/lose conditions.
///
/// Kept as a Value Object separate from the [Level] entity so the scoring
/// strategies depend only on these numbers, not on the whole level graph
/// (ISP/DIP). [parMoves] is the designer's target move count, [timeLimit] is
/// optional (only advanced levels are timed, per the enunciado) and
/// [basePoints] is the reward before penalties.
class LevelConfig {
  final int parMoves;
  final Duration? timeLimit;
  final int basePoints;

  const LevelConfig({
    required this.parMoves,
    required this.basePoints,
    this.timeLimit,
  });

  bool get isTimed => timeLimit != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LevelConfig &&
          other.parMoves == parMoves &&
          other.timeLimit == timeLimit &&
          other.basePoints == basePoints;

  @override
  int get hashCode => Object.hash(parMoves, timeLimit, basePoints);

  @override
  String toString() =>
      'LevelConfig(par: $parMoves, base: $basePoints, limit: $timeLimit)';
}
