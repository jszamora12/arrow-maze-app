import '../entities/cell.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';

/// The kinds of cell a level can contain.
enum CellType { arrow, wall, empty, exit }

/// **Factory Method**: an abstract creator whose [create] is overridden by each
/// concrete factory to produce one concrete [Cell] product.
///
/// Client code (the level builder, tests) depends on this abstraction and never
/// names `ArrowCell`, `WallCell`, … directly, so adding a new cell type means
/// adding a factory, not editing existing creation code (OCP).
abstract class CellFactory {
  const CellFactory();

  Cell create(CellId id, Position position, {Direction direction = Direction.up});
}

class ArrowCellFactory extends CellFactory {
  const ArrowCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      ArrowCell(id, position, direction);
}

class WallCellFactory extends CellFactory {
  const WallCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      WallCell(id, position);
}

class EmptyCellFactory extends CellFactory {
  const EmptyCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      EmptyCell(id, position);
}

class ExitCellFactory extends CellFactory {
  const ExitCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      ExitCell(id, position);
}

/// Selects the right [CellFactory] for a [CellType]. This Abstract-Factory-style
/// dispatch lets data-driven code (e.g. a JSON level builder) turn a type token
/// into the matching factory without a `switch` over concrete classes.
class CellFactoryProvider {
  static const Map<CellType, CellFactory> _factories = {
    CellType.arrow: ArrowCellFactory(),
    CellType.wall: WallCellFactory(),
    CellType.empty: EmptyCellFactory(),
    CellType.exit: ExitCellFactory(),
  };

  const CellFactoryProvider();

  CellFactory forType(CellType type) => _factories[type]!;
}
