import '../entities/cell.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';

/// Tipos de celda que puede contener un nivel.
enum CellType {
  arrow('arrow'),
  wall('wall'),
  empty('empty'),
  exit('exit');

  final String value;
  const CellType(this.value);
}

/// **Factory Method**: creador abstracto cuyo método [create] es sobreescrito
/// por cada fábrica concreta para producir un producto [Cell] concreto.
///
/// El código cliente (el constructor de niveles, los tests) depende de esta
/// abstracción y nunca nombra directamente `ArrowCell`, `WallCell`... así que
/// agregar un nuevo tipo de celda significa agregar una fábrica, no editar el
/// código de creación existente (principio OCP).
abstract class CellFactory {
  const CellFactory();

  /// Crea una celda del tipo correspondiente con la identidad, posición y
  /// dirección dadas.
  Cell create(CellId id, Position position,
      {Direction direction = Direction.up});
}

/// Fábrica concreta que produce [ArrowCell]s.
class ArrowCellFactory extends CellFactory {
  const ArrowCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      ArrowCell(id, position, direction);
}

/// Fábrica concreta que produce [WallCell]s.
class WallCellFactory extends CellFactory {
  const WallCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      WallCell(id, position);
}

/// Fábrica concreta que produce [EmptyCell]s.
class EmptyCellFactory extends CellFactory {
  const EmptyCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      EmptyCell(id, position);
}

/// Fábrica concreta que produce [ExitCell]s.
class ExitCellFactory extends CellFactory {
  const ExitCellFactory();

  @override
  Cell create(CellId id, Position position,
          {Direction direction = Direction.up}) =>
      ExitCell(id, position);
}

/// Selecciona la [CellFactory] correcta para un [CellType]. Este despacho de
/// estilo Abstract Factory permite que el código basado en datos (p.ej. un
/// constructor de niveles JSON) convierta un token de tipo en la fábrica
/// correspondiente sin un `switch` sobre clases concretas.
class CellFactoryProvider {
  static const Map<CellType, CellFactory> _fabricas = {
    CellType.arrow: ArrowCellFactory(),
    CellType.wall: WallCellFactory(),
    CellType.empty: EmptyCellFactory(),
    CellType.exit: ExitCellFactory(),
  };

  const CellFactoryProvider();

  /// Devuelve la fábrica correspondiente al [type] dado.
  CellFactory forType(CellType type) => _fabricas[type]!;
}
