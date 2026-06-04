/// Result of scoring a completed level.
///
/// Immutable Value Object that records the awarded [points] together with the
/// inputs that produced them ([moves], [time]) so the breakdown stays
/// transparent and the same VO can feed the leaderboard. Ordering is by points
/// descending (the natural leaderboard order), exposed via [Comparable].
class Score implements Comparable<Score> {
  final int points;
  final int moves;
  final Duration time;

  const Score({
    required this.points,
    required this.moves,
    required this.time,
  });

  /// Higher points rank first; ties broken by fewer moves, then less time.
  @override
  int compareTo(Score other) {
    if (points != other.points) return other.points.compareTo(points);
    if (moves != other.moves) return moves.compareTo(other.moves);
    return time.compareTo(other.time);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Score &&
          other.points == points &&
          other.moves == moves &&
          other.time == time;

  @override
  int get hashCode => Object.hash(points, moves, time);

  @override
  String toString() =>
      'Score(points: $points, moves: $moves, time: ${time.inSeconds}s)';
}
