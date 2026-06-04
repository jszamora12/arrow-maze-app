import 'board_component.dart';
import 'cell.dart';

/// Composite node of the board's structure: a named group of
/// [BoardComponent]s, which may themselves be cells or nested groups.
///
/// Treating a group and a single cell uniformly (both are [BoardComponent])
/// lets the [Board] answer "how many cells" or "give me every cell" by a single
/// delegated call, and lets levels organise cells into meaningful regions
/// (rows, rooms, quadrants) without the rest of the domain caring.
class BoardGroup implements BoardComponent {
  final String name;
  final List<BoardComponent> children;

  BoardGroup(this.name, [List<BoardComponent>? children])
      : children = children ?? <BoardComponent>[];

  /// Add a child component (a cell or another group).
  void add(BoardComponent component) => children.add(component);

  /// Remove a child component.
  void remove(BoardComponent component) => children.remove(component);

  @override
  int get cellCount =>
      children.fold(0, (sum, child) => sum + child.cellCount);

  @override
  List<Cell> collectCells() =>
      [for (final child in children) ...child.collectCells()];

  @override
  String toString() => 'BoardGroup($name, ${children.length} children)';
}
