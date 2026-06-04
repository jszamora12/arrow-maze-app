import 'cell.dart';

/// Component of the **Composite** pattern used to organise a board's cells.
///
/// The enunciado asks for a Composite of `BoardGroup` and `Cell` so that groups
/// of cells and individual cells are treated uniformly. A [Cell] is the leaf
/// (it implements this interface) and a `BoardGroup` is the composite. Any
/// structural query — how many cells, give me all cells — is answered the same
/// way whether the receiver is one cell or a whole region.
///
/// This structural containment is separate from the directed-graph adjacency
/// that drives traversal (which lives on the [Board] as edges): Composite says
/// *what cells exist and how they are grouped*; the graph says *how the player
/// moves between them*.
abstract class BoardComponent {
  /// Total number of leaf cells under this component.
  int get cellCount;

  /// Flattened list of every leaf cell under this component.
  List<Cell> collectCells();
}
