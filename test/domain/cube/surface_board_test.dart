import 'package:arrow_maze_app/domain/cube/cube_arrow.dart';
import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/cube_surface.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/entities/playable_board.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const surface = CubeSurface(5);

  CubeArrow arrow(String id, List<FaceCoord> body,
          {Direction dir = Direction.up}) =>
      CubeArrow(id: ArrowId(id), body: body, direction: dir);

  SurfaceBoard board({List<CubeArrow>? arrows, Set<FaceCoord> walls = const {}}) =>
      SurfaceBoard(
        id: const BoardId('cube-01'),
        surface: surface,
        walls: walls,
        arrows: arrows ??
            [
              arrow('a', const [
                FaceCoord(CubeFace.front, 3, 1),
                FaceCoord(CubeFace.front, 2, 1),
              ]),
            ],
      );

  test('should_be_a_playable_board', () {
    expect(board(), isA<PlayableBoard>());
  });

  test('should_report_remaining_arrows_and_not_cleared', () {
    final b = board();
    expect(b.remainingArrows, 1);
    expect(b.isCleared, isFalse);
  });

  test('should_find_arrow_at_occupied_cell', () {
    final b = board();
    expect(b.arrowAt(const FaceCoord(CubeFace.front, 2, 1))!.id,
        const ArrowId('a'));
    expect(b.arrowAt(const FaceCoord(CubeFace.back, 0, 0)), isNull);
  });

  test('should_clear_when_last_arrow_removed', () {
    final b = board();
    b.removeArrow(const ArrowId('a'));
    expect(b.isCleared, isTrue);
  });

  test('should_accept_a_body_that_crosses_a_seam', () {
    // El cuerpo pasa de FRONT a RIGHT por el borde derecho: debe ser contiguo.
    // step(front,(2,4),right) == right(2,0), así que son vecinas.
    expect(
      () => board(arrows: [
        arrow('spanning', const [
          FaceCoord(CubeFace.front, 2, 4),
          FaceCoord(CubeFace.right, 2, 0),
        ]),
      ]),
      returnsNormally,
    );
  });

  test('should_reject_non_contiguous_body', () {
    expect(
      () => board(arrows: [
        arrow('gap', const [
          FaceCoord(CubeFace.front, 0, 0),
          FaceCoord(CubeFace.front, 4, 4),
        ]),
      ]),
      throwsArgumentError,
    );
  });

  test('should_reject_overlapping_arrows', () {
    expect(
      () => board(arrows: [
        arrow('a', const [FaceCoord(CubeFace.front, 1, 1)]),
        arrow('b', const [FaceCoord(CubeFace.front, 1, 1)]),
      ]),
      throwsArgumentError,
    );
  });

  test('should_reject_arrow_on_a_wall', () {
    expect(
      () => board(
        arrows: [arrow('a', const [FaceCoord(CubeFace.front, 1, 1)])],
        walls: {const FaceCoord(CubeFace.front, 1, 1)},
      ),
      throwsArgumentError,
    );
  });
}
