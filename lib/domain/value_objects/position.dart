import 'direction.dart';

/// Spatial coordinate of a cell within a level layout.
///
/// Although the board is traversed as a directed graph (adjacency lives in the
/// edges), every node still carries a [Position] so that grid-shaped levels can
/// be laid out and rendered, and so a grid-based level builder can infer edges
/// from positions. The graph remains the source of truth for traversal; this
/// Value Object is a layout hint.
///
/// Immutable and compared by value. A `z` axis is intentionally absent for now,
/// but the graph model already supports arbitrary topology, leaving 3D as a
/// future extension of this VO without touching traversal.
class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  /// The neighbouring grid position one step toward [direction], assuming the
  /// conventional screen orientation (row grows downward).
  Position step(Direction direction) {
    switch (direction) {
      case Direction.up:
        return Position(row - 1, col);
      case Direction.down:
        return Position(row + 1, col);
      case Direction.left:
        return Position(row, col - 1);
      case Direction.right:
        return Position(row, col + 1);
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Position($row, $col)';
}
