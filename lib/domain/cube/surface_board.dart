import '../entities/playable_board.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/board_id.dart';
import 'cube_arrow.dart';
import 'cube_surface.dart';
import 'face_coord.dart';

/// El campo de juego 3D y la **raíz del agregado**: la superficie continua de un
/// cubo (seis caras `n × n` cosidas por [CubeSurface]) sobre la que viven las
/// [CubeArrow] enredadas. Es el análogo de `Board`, y como él **protege sus
/// invariantes**: cada flecha reposa sobre celdas válidas (no paredes), ningún
/// par de flechas se solapa, y el cuerpo de cada flecha es contiguo sobre la
/// superficie (contando los cruces de costura).
///
/// Implementa [PlayableBoard] para que [GameSession] pueda coordinar una partida
/// sobre él sin conocer su geometría (la costura OCP). Su API rica —`arrowAt`,
/// `arrows`, paredes, la [surface]— la consumirán el servicio de disparo y el
/// pintor del cubo en las fases siguientes.
class SurfaceBoard implements PlayableBoard {
  /// Identidad estable del tablero.
  final BoardId id;

  /// La topología del cubo (tamaño de cara + costuras).
  final CubeSurface surface;

  final Set<FaceCoord> _walls;
  final Map<ArrowId, CubeArrow> _arrows;

  SurfaceBoard._(this.id, this.surface, this._walls, this._arrows);

  /// Construye la superficie validando los invariantes del agregado.
  factory SurfaceBoard({
    required BoardId id,
    required CubeSurface surface,
    Set<FaceCoord> walls = const {},
    List<CubeArrow> arrows = const [],
  }) {
    for (final wall in walls) {
      if (!surface.inBounds(wall.row, wall.col)) {
        throw ArgumentError('la pared $wall cae fuera de la superficie');
      }
    }

    final occupied = <FaceCoord, ArrowId>{};
    final byId = <ArrowId, CubeArrow>{};
    for (final arrow in arrows) {
      if (byId.containsKey(arrow.id)) {
        throw ArgumentError('flecha duplicada ${arrow.id}');
      }
      final body = arrow.body;
      for (var i = 0; i < body.length; i++) {
        final cell = body[i];
        if (!surface.inBounds(cell.row, cell.col)) {
          throw ArgumentError(
              'la flecha ${arrow.id} pisa $cell, fuera de la superficie');
        }
        if (walls.contains(cell)) {
          throw ArgumentError('la flecha ${arrow.id} pisa una pared en $cell');
        }
        final other = occupied[cell];
        if (other != null) {
          throw ArgumentError(
              'las flechas ${arrow.id} y $other se solapan en $cell');
        }
        occupied[cell] = arrow.id;
        if (i > 0 && !surface.areAdjacent(body[i - 1], cell)) {
          throw ArgumentError('el cuerpo de la flecha ${arrow.id} no es '
              'contiguo entre ${body[i - 1]} y $cell');
        }
      }
      byId[arrow.id] = arrow;
    }

    return SurfaceBoard._(id, surface, Set.of(walls), byId);
  }

  /// Celdas por lado de cada cara.
  int get n => surface.n;

  /// `true` si [cell] es una celda existente de la superficie.
  bool hasCellAt(FaceCoord cell) => surface.inBounds(cell.row, cell.col);

  bool isWallAt(FaceCoord cell) => _walls.contains(cell);

  Set<FaceCoord> get walls => Set.unmodifiable(_walls);

  // --- Flechas ---

  List<CubeArrow> get arrows => List.unmodifiable(_arrows.values);

  @override
  int get remainingArrows => _arrows.length;

  @override
  bool get isCleared => _arrows.isEmpty;

  @override
  CubeArrow arrowById(ArrowId id) {
    final arrow = _arrows[id];
    if (arrow == null) throw ArgumentError('no hay flecha con id $id');
    return arrow;
  }

  /// La flecha que ocupa [cell], o `null` — hit-test del tap del jugador.
  CubeArrow? arrowAt(FaceCoord cell) {
    for (final arrow in _arrows.values) {
      if (arrow.occupies(cell)) return arrow;
    }
    return null;
  }

  @override
  void removeArrow(ArrowId id) {
    if (_arrows.remove(id) == null) {
      throw ArgumentError('no hay flecha con id $id');
    }
  }

  @override
  String toString() =>
      'SurfaceBoard(cubo n=$n, ${_arrows.length} flechas restantes)';
}
