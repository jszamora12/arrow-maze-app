import '../value_objects/arrow_id.dart';
import '../value_objects/board_id.dart';
import '../value_objects/direction.dart';
import 'cube_arrow.dart';
import 'cube_face.dart';
import 'cube_surface.dart';
import 'face_coord.dart';
import 'surface_board.dart';

/// **Concrete Builder** del cubo: construye una [SurfaceBoard] desde datos
/// parseados de un JSON. Es el gemelo de `JsonBoardBuilder` (2D) para la
/// geometría de superficie; añadirlo no toca el builder plano (OCP).
///
/// El Director (`BoardFromJsonDirector`) lo elige cuando el layout declara
/// `"dimension": "cube"`, y le alimenta la metadata, las paredes y las flechas
/// en orden antes de llamar a [build].
class JsonCubeBoardBuilder {
  BoardId _boardId = const BoardId('cube');
  int _n = 5;
  final List<CubeArrow> _arrows = [];
  final Set<FaceCoord> _walls = {};

  /// Recibe la identidad del tablero y el tamaño de cara desde el Director.
  void setMetadata(BoardId boardId, int n) {
    _boardId = boardId;
    _n = n;
  }

  void addWall(Map<String, dynamic> data) => _walls.add(_coord(data));

  void addArrow(Map<String, dynamic> data) {
    final body = (data['body'] as List)
        .cast<Map<String, dynamic>>()
        .map(_coord)
        .toList();
    final direction = Direction.values
        .firstWhere((d) => d.value == (data['direction'] as String));

    _arrows.add(CubeArrow(
      id: ArrowId(data['id'] as String),
      body: body,
      direction: direction,
      colorIndex: (data['color'] as int?) ?? 0,
    ));
  }

  SurfaceBoard build() => SurfaceBoard(
        id: _boardId,
        surface: CubeSurface(_n),
        walls: Set.of(_walls),
        arrows: List.of(_arrows),
      );

  void reset() {
    _arrows.clear();
    _walls.clear();
    _boardId = const BoardId('cube');
    _n = 5;
  }

  FaceCoord _coord(Map<String, dynamic> data) => FaceCoord(
        _face(data['face'] as String),
        data['row'] as int,
        data['col'] as int,
      );

  CubeFace _face(String value) =>
      CubeFace.values.firstWhere((f) => f.name == value);
}
