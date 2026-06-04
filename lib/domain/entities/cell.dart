import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';
import 'board_component.dart';

/// Interfaz de capacidad para celdas que el jugador puede interactuar rotando.
///
/// Este es el punto de **Segregación de Interfaces (ISP)** del proyecto: el código
/// que reacciona a un toque depende de [Interactive] y no de toda la API de [Cell].
/// Las celdas que no se pueden rotar (paredes, vacías, salidas) simplemente no la
/// implementan. El ejemplo `IRenderable` del enunciado NO está aquí intencionalmente
/// — renderizar es responsabilidad de la capa Framework y meterlo aquí violaría la
/// Regla de Dependencia; la capa Framework mapea el tipo de celda a su visual.
abstract interface class Interactive {
  /// Rotar la flecha 90° en sentido horario (un toque del jugador).
  void rotate();
}

/// Un nodo del grafo del tablero. Clase base de los productos del **Factory Method**.
///
/// Una celda es una *entidad*: tiene identidad ([id]) y, para las celdas de flecha,
/// estado mutable (la flecha rota durante el juego). Siguiendo DDD, la igualdad
/// es por identidad, nunca por atributos. También es la hoja del **Composite**,
/// por lo que implementa [BoardComponent].
///
/// Las subclases se mantienen sustituibles (LSP): donde se espera una [Cell], una
/// [WallCell] o [ArrowCell] funciona, porque las preguntas compartidas se responden
/// mediante los getters [isTraversable], [isInteractive] e [isExit] en lugar de
/// comprobaciones de tipo.
abstract class Cell implements BoardComponent {
  final CellId id;
  final Position position;

  Cell(this.id, this.position);

  /// Si el personaje en movimiento puede pararse sobre / pasar por esta celda.
  bool get isTraversable;

  /// Si el jugador puede rotar la flecha de esta celda.
  bool get isInteractive;

  /// Si llegar a esta celda gana el nivel.
  bool get isExit;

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

/// Celda que contiene una flecha rotable. El camino fluye por ella en la
/// [direction] actual de la flecha. Es el único tipo de celda [Interactive].
class ArrowCell extends Cell implements Interactive {
  /// Dirección actual hacia donde apunta la flecha de esta celda.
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

/// Pared sólida. Bloquea el camino y no se puede rotar.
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

/// Hueco vacío. Permite que los niveles tengan formas no rectangulares arbitrarias;
/// no forma parte del camino jugable.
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

/// La meta. Llegar a ella termina el nivel con victoria. Transitable pero no
/// interactiva (no se puede rotar la salida).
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
