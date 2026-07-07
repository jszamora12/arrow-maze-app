import '../value_objects/board_id.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import 'board_component.dart';
import 'cell.dart';

/// El campo de juego y la **raíz del agregado** (aggregate root) de todo lo que
/// contiene.
///
/// El tablero se modela como un **grafo dirigido**: los nodos son [Cell]s
/// identificadas por [CellId] y las aristas son adyacencias dirigidas etiquetadas
/// por [Direction]. Esta fue la decisión tomada en clase — soporta formas de
/// tablero arbitrarias y escala a 3D (una arista puede apuntar a cualquier nodo,
/// no solo a un vecino de cuadrícula), mientras que una cuadrícula simple es solo
/// el caso especial donde cada arista sigue el delta de posición.
///
/// La estructura (qué celdas existen, cómo se agrupan) se mantiene como
/// **Composite** a través de [root]; la adyacencia (cómo se mueve el personaje)
/// se mantiene en el mapa de aristas. Como raíz del agregado, el tablero protege
/// sus invariantes: la celda inicial debe existir y ser transitable, y las aristas
/// solo pueden referenciar celdas que pertenezcan al tablero.
class Board {
  /// Identidad estable del tablero.
  final BoardId id;

  /// Mapa de id de celda a su objeto celda (índice de nodos del grafo).
  final Map<CellId, Cell> _cells;

  /// Mapa de aristas: cellId → (dirección → cellId destino).
  final Map<CellId, Map<Direction, CellId>> _edges;

  /// Raíz del Composite que describe cómo se agrupan las celdas del tablero.
  /// Tipado como [BoardComponent] para permitir cualquier composición (LSP).
  final BoardComponent root;

  /// Identificador de la celda donde comienza el personaje.
  final CellId startCellId;

  Board._(this.id, this._cells, this._edges, this.root, this.startCellId);

  /// Construye un tablero desde un [id], un [root] Composite y un [startCellId],
  /// validando los invariantes del agregado.
  factory Board({
    required BoardId id,
    required BoardComponent root,
    required CellId startCellId,
  }) {
    final cells = {for (final c in root.collectCells()) c.id: c};
    final start = cells[startCellId];
    if (start == null) {
      throw ArgumentError('startCellId $startCellId no pertenece al tablero');
    }
    if (!start.isTraversable) {
      throw ArgumentError('la celda inicial $startCellId debe ser transitable');
    }
    return Board._(id, cells, {}, root, startCellId);
  }

  /// Conecta [from] con [to] mediante una arista dirigida etiquetada [direction].
  void connect(CellId from, Direction direction, CellId to) {
    if (!_cells.containsKey(from)) {
      throw ArgumentError('celda origen desconocida: $from');
    }
    if (!_cells.containsKey(to)) {
      throw ArgumentError('celda destino desconocida: $to');
    }
    (_edges[from] ??= <Direction, CellId>{})[direction] = to;
  }

  /// La celda que se alcanza saliendo de [from] en [direction], o `null` si no
  /// existe esa arista (el camino saldría del tablero).
  Cell? neighbor(CellId from, Direction direction) {
    final toId = _edges[from]?[direction];
    return toId == null ? null : _cells[toId];
  }

  /// Busca una celda por id; lanza excepción si no pertenece al tablero.
  Cell cellById(CellId id) {
    final cell = _cells[id];
    if (cell == null) throw ArgumentError('no hay celda con id $id');
    return cell;
  }

  /// Rota la flecha de una celda interactiva; lanza excepción para celdas no
  /// interactivas.
  void rotateCell(CellId id) {
    final cell = cellById(id);
    if (cell is! Interactive) {
      throw StateError('la celda $id no es interactiva y no se puede rotar');
    }
    (cell as Interactive).rotate();
  }

  /// Número total de celdas (delegado a la raíz del Composite).
  int get cellCount => root.cellCount;

  /// Todas las celdas del tablero (delegado a la raíz del Composite).
  List<Cell> get cells => root.collectCells();

  /// Celdas que el jugador puede rotar.
  List<Cell> get interactiveCells =>
      cells.where((c) => c.isInteractive).toList();

  /// La celda en la que comienza el personaje.
  Cell get startCell => cellById(startCellId);

  @override
  String toString() => 'Board($cellCount celdas, inicio: $startCellId)';
}
