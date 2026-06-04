import 'cell_id.dart';

/// How a single step of the moving player ended.
enum MoveStatus {
  /// Advanced to a traversable neighbour that is not the exit.
  moved,

  /// Advanced onto the exit cell — the level is solved.
  reachedExit,

  /// The arrow points at a non-traversable cell (wall or empty).
  blocked,

  /// The arrow points off the board (no edge in that direction).
  offBoard,
}

/// Outcome of resolving the full path from the start cell by following arrows.
enum PathOutcome {
  /// The path reaches the exit cell — victory.
  reachedExit,

  /// The path runs into a wall or empty cell.
  blocked,

  /// The path leaves the board (a missing edge).
  offBoard,

  /// The path enters a cycle and never terminates — the player is stuck.
  looped,
}

/// Result of advancing the player one cell.
class MoveResult {
  final MoveStatus status;

  /// The cell moved onto, or `null` when the move did not happen
  /// ([MoveStatus.blocked] or [MoveStatus.offBoard]).
  final CellId? to;

  const MoveResult(this.status, [this.to]);

  bool get didMove =>
      status == MoveStatus.moved || status == MoveStatus.reachedExit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoveResult && other.status == status && other.to == to;

  @override
  int get hashCode => Object.hash(status, to);

  @override
  String toString() => 'MoveResult($status, $to)';
}

/// Result of resolving the whole path: the cells visited and how it ended.
class PathResult {
  final List<CellId> path;
  final PathOutcome outcome;

  const PathResult(this.path, this.outcome);

  bool get isVictory => outcome == PathOutcome.reachedExit;

  @override
  String toString() => 'PathResult($outcome, ${path.length} cells)';
}
