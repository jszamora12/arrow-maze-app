import '../value_objects/cell_id.dart';
import '../value_objects/position.dart';
import 'board_component.dart';

/// Un tile del tablero. Clase base de los productos del **Factory Method**.
///
/// Los tiles definen la *forma* del tablero (que puede ser irregular: un tile
/// existe o no en cada posición). Son entidades con identidad ([id]) y son la
/// hoja del **Composite**, por lo que implementan [BoardComponent].
///
/// Las subclases se mantienen sustituibles (LSP): donde se espera una [Cell],
/// una [WallCell] o una [FloorCell] funciona, porque la pregunta compartida se
/// responde con el getter [isTraversable] en lugar de comprobaciones de tipo.
/// La interacción del jugador no vive aquí: se toca una flecha ([Arrow]), no
/// un tile.
abstract class Cell implements BoardComponent {
  final CellId id;
  final Position position;

  Cell(this.id, this.position);

  /// Si una flecha puede ocupar / atravesar este tile.
  bool get isTraversable;

  // --- Hoja del Composite ---
  @override
  int get cellCount => 1;

  @override
  List<Cell> collectCells() => [this];

  // --- Igualdad por identidad de entidad ---
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Cell && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Tile de suelo: las flechas pueden reposar sobre él y atravesarlo al volar.
class FloorCell extends Cell {
  FloorCell(super.id, super.position);

  @override
  bool get isTraversable => true;

  @override
  String toString() => 'FloorCell($id, $position)';
}

/// Pared sólida: ninguna flecha puede ocuparla ni atravesarla al dispararse.
/// Da profundidad al puzzle en niveles difíciles.
class WallCell extends Cell {
  WallCell(super.id, super.position);

  @override
  bool get isTraversable => false;

  @override
  String toString() => 'WallCell($id, $position)';
}
