import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';
import 'board_component.dart';

/// Capability interface for cells the player can interact with by rotating.
///
/// This is the project's **Interface Segregation** seam: code that reacts to a
/// tap depends on [Interactive], not on the whole [Cell] API, and cells that
/// cannot be rotated (walls, empties, exits) simply do not implement it. The
/// enunciado's `IRenderable` example is intentionally *not* here — rendering is
/// a framework concern and would violate the Dependency Rule if it lived in the
/// domain; the framework layer maps a cell's type to its visual.
abstract interface class Interactive {
  /// Rotate the arrow 90° clockwise (one tap).
  void rotate();
}

/// A node of the board graph. Base class of the **Factory Method** products.
///
/// A cell is an *entity*: it has identity ([id]) and, for arrow cells, mutable
/// state (the arrow rotates during play). Following DDD, equality is by
/// identity, never by attributes. It is also the **Composite** leaf, so it
/// implements [BoardComponent].
///
/// Subclasses are kept substitutable (LSP): anywhere a [Cell] is expected, a
/// [WallCell] or [ArrowCell] works, because shared questions are answered
/// through the [isTraversable], [isInteractive] and [isExit] getters rather
/// than by type checks.
abstract class Cell implements BoardComponent {
  final CellId id;
  final Position position;

  Cell(this.id, this.position);

  /// Whether the moving player can stand on / pass through this cell.
  bool get isTraversable;

  /// Whether the player can rotate this cell's arrow.
  bool get isInteractive;

  /// Whether reaching this cell wins the level.
  bool get isExit;

  // --- Composite leaf ---
  @override
  int get cellCount => 1;

  @override
  List<Cell> collectCells() => [this];

  // --- Entity identity equality ---
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Cell && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A cell holding a rotatable arrow. The path flows through it in the arrow's
/// current [direction]. The only [Interactive] cell type.
class ArrowCell extends Cell implements Interactive {
  Direction direction;

  ArrowCell(super.id, super.position, this.direction);

  @override
  bool get isTraversable => true;

  @override
  bool get isInteractive => true;

  @override
  bool get isExit => false;

  @override
  void rotate() => direction = direction.clockwise;

  @override
  String toString() => 'ArrowCell($id, $position, $direction)';
}

/// A solid wall. Blocks the path and cannot be rotated.
class WallCell extends Cell {
  WallCell(super.id, super.position);

  @override
  bool get isTraversable => false;

  @override
  bool get isInteractive => false;

  @override
  bool get isExit => false;

  @override
  String toString() => 'WallCell($id, $position)';
}

/// An empty gap. Lets levels take arbitrary, non-rectangular shapes; not part
/// of the playable path.
class EmptyCell extends Cell {
  EmptyCell(super.id, super.position);

  @override
  bool get isTraversable => false;

  @override
  bool get isInteractive => false;

  @override
  bool get isExit => false;

  @override
  String toString() => 'EmptyCell($id, $position)';
}

/// The goal. Reaching it ends the level in victory. Traversable but not
/// interactive (you cannot rotate the exit).
class ExitCell extends Cell {
  ExitCell(super.id, super.position);

  @override
  bool get isTraversable => true;

  @override
  bool get isInteractive => false;

  @override
  bool get isExit => true;

  @override
  String toString() => 'ExitCell($id, $position)';
}
