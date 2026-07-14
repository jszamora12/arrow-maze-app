import '../value_objects/arrow_id.dart';
import '../value_objects/board_id.dart';
import '../value_objects/position.dart';
import 'arrow.dart';
import 'board_component.dart';
import 'cell.dart';
import 'playable_board.dart';

/// El campo de juego y la **raíz del agregado** de todo lo que contiene.
///
/// El tablero tiene dos capas: los *tiles* (la forma, posiblemente irregular,
/// organizada como **Composite** a través de [root]) y las *flechas* enredadas
/// sobre ellos. No hay celda de inicio ni meta: el objetivo es despejar todas
/// las flechas.
///
/// Como raíz del agregado, el tablero protege sus invariantes: cada flecha
/// reposa íntegramente sobre tiles de suelo, ningún par de flechas se solapa,
/// y no hay dos tiles en la misma posición.
///
/// Implementa [PlayableBoard] (la costura hacia [GameSession]) — ya cumplía todo
/// su contrato, así que la conformidad es puramente aditiva y no cambia nada de
/// su comportamiento; solo declara que un tablero plano es un tablero jugable
/// como lo es la superficie de un cubo.
class Board implements PlayableBoard {
  /// Identidad estable del tablero.
  final BoardId id;

  /// Raíz del Composite que describe qué tiles existen y cómo se agrupan.
  final BoardComponent root;

  final Map<Position, Cell> _tilesByPosition;
  final Map<ArrowId, Arrow> _arrows;

  Board._(this.id, this.root, this._tilesByPosition, this._arrows);

  /// Construye un tablero validando los invariantes del agregado.
  factory Board({
    required BoardId id,
    required BoardComponent root,
    List<Arrow> arrows = const [],
  }) {
    final tiles = <Position, Cell>{};
    for (final cell in root.collectCells()) {
      if (tiles.containsKey(cell.position)) {
        throw ArgumentError('dos tiles en la misma posición ${cell.position}');
      }
      tiles[cell.position] = cell;
    }

    final occupied = <Position, ArrowId>{};
    final byId = <ArrowId, Arrow>{};
    for (final arrow in arrows) {
      if (byId.containsKey(arrow.id)) {
        throw ArgumentError('flecha duplicada ${arrow.id}');
      }
      for (final pos in arrow.body) {
        final tile = tiles[pos];
        if (tile == null || !tile.isTraversable) {
          throw ArgumentError(
              'la flecha ${arrow.id} pisa $pos, que no es un tile de suelo');
        }
        final other = occupied[pos];
        if (other != null) {
          throw ArgumentError(
              'las flechas ${arrow.id} y $other se solapan en $pos');
        }
        occupied[pos] = arrow.id;
      }
      byId[arrow.id] = arrow;
    }

    return Board._(id, root, tiles, byId);
  }

  // --- Tiles (forma del tablero) ---

  bool hasTileAt(Position position) => _tilesByPosition.containsKey(position);

  /// El tile en [position], o `null` si el tablero no llega hasta ahí.
  Cell? tileAt(Position position) => _tilesByPosition[position];

  bool isWallAt(Position position) {
    final tile = _tilesByPosition[position];
    return tile != null && !tile.isTraversable;
  }

  /// Posiciones de todas las paredes (para la simulación del disparo).
  Set<Position> get wallPositions => {
        for (final tile in _tilesByPosition.values)
          if (!tile.isTraversable) tile.position,
      };

  /// Número total de tiles (delegado a la raíz del Composite).
  int get cellCount => root.cellCount;

  /// Todos los tiles del tablero (delegado a la raíz del Composite).
  List<Cell> get cells => root.collectCells();

  // --- Flechas ---

  List<Arrow> get arrows => List.unmodifiable(_arrows.values);

  @override
  int get remainingArrows => _arrows.length;

  /// `true` cuando no queda ninguna flecha — condición de victoria.
  @override
  bool get isCleared => _arrows.isEmpty;

  @override
  Arrow arrowById(ArrowId id) {
    final arrow = _arrows[id];
    if (arrow == null) throw ArgumentError('no hay flecha con id $id');
    return arrow;
  }

  /// La flecha que ocupa [position], o `null` — hit-test del tap del jugador.
  Arrow? arrowAt(Position position) {
    for (final arrow in _arrows.values) {
      if (arrow.occupies(position)) return arrow;
    }
    return null;
  }

  /// Quita una flecha despejada. Solo el ciclo de disparo debe llamarlo.
  @override
  void removeArrow(ArrowId id) {
    if (_arrows.remove(id) == null) {
      throw ArgumentError('no hay flecha con id $id');
    }
  }

  @override
  String toString() =>
      'Board($cellCount tiles, ${_arrows.length} flechas restantes)';
}
