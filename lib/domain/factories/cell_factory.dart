import '../entities/cell.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/position.dart';

/// Tipos de tile que un nivel puede declarar en su layout.
enum CellType {
  floor('floor'),
  wall('wall');

  final String value;
  const CellType(this.value);
}

/// **Factory Method**: creador abstracto. Cada fábrica concreta sabe construir
/// un tipo de tile; añadir un tipo nuevo es añadir una fábrica sin tocar el
/// código que consume tiles (OCP).
abstract class CellFactory {
  const CellFactory();

  Cell create(CellId id, Position position);
}

class FloorCellFactory extends CellFactory {
  const FloorCellFactory();

  @override
  Cell create(CellId id, Position position) => FloorCell(id, position);
}

class WallCellFactory extends CellFactory {
  const WallCellFactory();

  @override
  Cell create(CellId id, Position position) => WallCell(id, position);
}

/// Proveedor estilo Abstract Factory: mapea el [CellType] declarado en el JSON
/// del nivel a su fábrica concreta.
class CellFactoryProvider {
  static const Map<CellType, CellFactory> _fabricas = {
    CellType.floor: FloorCellFactory(),
    CellType.wall: WallCellFactory(),
  };

  const CellFactoryProvider();

  /// Devuelve la fábrica correspondiente al [type] dado.
  CellFactory forType(CellType type) => _fabricas[type]!;
}
