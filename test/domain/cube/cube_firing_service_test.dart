import 'package:arrow_maze_app/domain/cube/cube_arrow.dart';
import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/cube_firing_service.dart';
import 'package:arrow_maze_app/domain/cube/cube_surface.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 2 — física de disparo del cubo (Opción 1: despegue en el borde).
void main() {
  const surface = CubeSurface(5);
  const firing = CubeFiringService();

  CubeArrow arrow(String id, List<FaceCoord> body, Direction dir) =>
      CubeArrow(id: ArrowId(id), body: body, direction: dir);

  SurfaceBoard board(List<CubeArrow> arrows, {Set<FaceCoord> walls = const {}}) =>
      SurfaceBoard(
        id: const BoardId('cube-01'),
        surface: surface,
        walls: walls,
        arrows: arrows,
      );

  test('should_clear_when_path_to_border_is_free', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right);
    final result = firing.fire(board([a]), const ArrowId('a'));
    expect(result.isCleared, isTrue);
  });

  test('should_block_on_wall_in_the_heading_path', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right);
    final result = firing.fire(
      board([a], walls: {const FaceCoord(CubeFace.front, 2, 3)}),
      const ArrowId('a'),
    );
    expect(result.isCleared, isFalse);
    expect(result.blockedByWall, isTrue);
  });

  test('should_block_on_another_arrow_in_the_heading_path', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right);
    final b = arrow('b', const [FaceCoord(CubeFace.front, 2, 3)], Direction.up);
    final result = firing.fire(board([a, b]), const ArrowId('a'));
    expect(result.isCleared, isFalse);
    expect(result.blockedBy, const ArrowId('b'));
  });

  test('should_ignore_obstacles_beyond_the_face_border', () {
    // Regla Opción 1: la flecha despega en SU borde; lo que hay en la cara
    // vecina (más allá del borde) no bloquea.
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right);
    final beyond = arrow('b', const [FaceCoord(CubeFace.right, 2, 2)], Direction.up);
    final result = firing.fire(board([a, beyond]), const ArrowId('a'));
    expect(result.isCleared, isTrue);
  });

  test('should_ignore_obstacles_behind_the_head', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 3)], Direction.right);
    final behind = arrow('b', const [FaceCoord(CubeFace.front, 2, 1)], Direction.up);
    final result = firing.fire(board([a, behind]), const ArrowId('a'));
    expect(result.isCleared, isTrue);
  });

  test('should_clear_immediately_when_head_sits_on_the_border', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 4)], Direction.right);
    final result = firing.fire(board([a]), const ArrowId('a'));
    expect(result.isCleared, isTrue);
  });
}
