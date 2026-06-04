import 'board_component.dart';
import 'cell.dart';

/// Nodo compuesto de la estructura del tablero: un grupo con nombre de
/// [BoardComponent]s que pueden ser celdas u otros grupos anidados.
///
/// Tratar un grupo y una celda individual de forma uniforme (ambos son
/// [BoardComponent]) permite que el [Board] responda "cuántas celdas" o "dame
/// todas las celdas" con una única llamada delegada, y que los niveles organicen
/// las celdas en regiones significativas (filas, habitaciones, cuadrantes) sin
/// que el resto del dominio lo sepa.
class BoardGroup implements BoardComponent {
  /// Nombre descriptivo de este grupo (para depuración y diseño de niveles).
  final String name;

  /// Hijos directos de este grupo (celdas u otros grupos).
  final List<BoardComponent> children;

  BoardGroup(this.name, [List<BoardComponent>? children])
      : children = children ?? <BoardComponent>[];

  /// Agrega un componente hijo (una celda u otro grupo).
  void add(BoardComponent component) => children.add(component);

  /// Elimina un componente hijo.
  void remove(BoardComponent component) => children.remove(component);

  @override
  int get cellCount =>
      children.fold(0, (sum, child) => sum + child.cellCount);

  @override
  List<Cell> collectCells() =>
      [for (final child in children) ...child.collectCells()];

  @override
  String toString() => 'BoardGroup($name, ${children.length} hijos)';
}
