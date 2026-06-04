import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import 'board_group.dart';
import 'cell.dart';

/// The playing field, and the **aggregate root** for everything inside it.
///
/// The board is modelled as a **directed graph**: nodes are [Cell]s addressed
/// by [CellId] and edges are directed adjacencies labelled by [Direction].
/// This is the decision taken in class — it supports arbitrary board shapes and
/// scales to 3D (an edge can point at any node, not just a grid neighbour),
/// while a plain grid is just the special case where every edge follows the
/// position delta.
///
/// Structure (which cells exist, how they are grouped) is held as a
/// **Composite** via [root]; adjacency (how the player moves) is held as the
/// edge map. As the aggregate root, the board guards its invariants: the start
/// cell must exist and be traversable, and edges may only reference cells that
/// belong to the board.
class Board {
  final Map<CellId, Cell> _cells;
  final Map<CellId, Map<Direction, CellId>> _edges;

  /// Composite root describing how the board's cells are grouped.
  final BoardGroup root;

  /// Where the moving player begins.
  final CellId startCellId;

  Board._(this._cells, this._edges, this.root, this.startCellId);

  /// Build a board from a Composite [root] and a [startCellId], validating the
  /// aggregate's invariants.
  factory Board({required BoardGroup root, required CellId startCellId}) {
    final cells = {for (final c in root.collectCells()) c.id: c};
    final start = cells[startCellId];
    if (start == null) {
      throw ArgumentError('startCellId $startCellId is not on the board');
    }
    if (!start.isTraversable) {
      throw ArgumentError('start cell $startCellId must be traversable');
    }
    return Board._(cells, {}, root, startCellId);
  }

  /// Connect [from] to [to] with a directed edge labelled [direction].
  void connect(CellId from, Direction direction, CellId to) {
    if (!_cells.containsKey(from)) {
      throw ArgumentError('unknown source cell $from');
    }
    if (!_cells.containsKey(to)) {
      throw ArgumentError('unknown target cell $to');
    }
    (_edges[from] ??= <Direction, CellId>{})[direction] = to;
  }

  /// The cell reached by leaving [from] in [direction], or `null` if no edge
  /// exists that way (the path would leave the board).
  Cell? neighbor(CellId from, Direction direction) {
    final toId = _edges[from]?[direction];
    return toId == null ? null : _cells[toId];
  }

  /// Look up a cell by id; throws if it does not belong to the board.
  Cell cellById(CellId id) {
    final cell = _cells[id];
    if (cell == null) throw ArgumentError('no cell with id $id');
    return cell;
  }

  /// Rotate the arrow of an interactive cell; throws for non-interactive cells.
  void rotateCell(CellId id) {
    final cell = cellById(id);
    if (cell is! Interactive) {
      throw StateError('cell $id is not interactive and cannot be rotated');
    }
    (cell as Interactive).rotate();
  }

  /// Total number of cells (delegated to the Composite root).
  int get cellCount => root.cellCount;

  /// Every cell on the board (delegated to the Composite root).
  List<Cell> get cells => root.collectCells();

  /// Cells the player can rotate.
  List<Cell> get interactiveCells =>
      cells.where((c) => c.isInteractive).toList();

  /// The cell the player starts on.
  Cell get startCell => cellById(startCellId);

  @override
  String toString() => 'Board($cellCount cells, start: $startCellId)';
}
