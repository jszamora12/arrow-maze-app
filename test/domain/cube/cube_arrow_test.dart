import 'package:arrow_maze_app/domain/cube/cube_arrow.dart';
import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/entities/interactive.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CubeArrow arrow({List<FaceCoord>? body, Direction dir = Direction.up}) =>
      CubeArrow(
        id: const ArrowId('a1'),
        body: body ??
            const [
              FaceCoord(CubeFace.front, 3, 1),
              FaceCoord(CubeFace.front, 2, 1),
            ],
        direction: dir,
      );

  test('should_expose_head_as_last_body_cell', () {
    expect(arrow().head, const FaceCoord(CubeFace.front, 2, 1));
  });

  test('should_detect_occupied_cells', () {
    final a = arrow();
    expect(a.occupies(const FaceCoord(CubeFace.front, 3, 1)), isTrue);
    expect(a.occupies(const FaceCoord(CubeFace.front, 0, 0)), isFalse);
  });

  test('should_be_interactive_for_uniform_handling', () {
    expect(arrow(), isA<Interactive>());
  });

  test('should_rotate_head_clockwise', () {
    final a = arrow(dir: Direction.up);
    a.rotate();
    expect(a.direction, Direction.right);
  });

  test('should_reject_empty_body', () {
    expect(
      () => CubeArrow(
          id: const ArrowId('a'), body: const [], direction: Direction.up),
      throwsArgumentError,
    );
  });

  test('should_reject_repeated_cells', () {
    expect(
      () => arrow(body: const [
        FaceCoord(CubeFace.front, 1, 1),
        FaceCoord(CubeFace.front, 1, 1),
      ]),
      throwsArgumentError,
    );
  });

  test('should_be_equal_by_identity', () {
    expect(arrow() == arrow(), isTrue);
  });
}
