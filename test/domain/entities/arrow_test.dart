import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('Arrow', () {
    test('should_expose_head_as_last_body_cell_when_built', () {
      // Arrange: cuerpo de cola a cabeza
      final a = arrow('a1', Direction.up, [(2, 0), (1, 0), (0, 0)]);

      // Assert
      expect(a.head, const Position(0, 0));
      expect(a.length, 3);
    });

    test('should_reject_body_when_cells_are_not_contiguous', () {
      expect(
        () => arrow('a1', Direction.up, [(0, 0), (2, 0)]),
        throwsArgumentError,
      );
    });

    test('should_reject_body_when_cells_repeat', () {
      expect(
        () => arrow('a1', Direction.up, [(0, 0), (0, 1), (0, 0)]),
        throwsArgumentError,
      );
    });

    test('should_reject_body_when_empty', () {
      expect(() => arrow('a1', Direction.up, []), throwsArgumentError);
    });

    test('should_translate_whole_body_when_simulating_flight', () {
      // Arrange
      final a = arrow('a1', Direction.right, [(1, 0), (1, 1)]);

      // Act: traslación rígida de 2 pasos
      final moved = a.translatedBody(2);

      // Assert
      expect(moved, [const Position(1, 2), const Position(1, 3)]);
    });

    test('should_rotate_head_clockwise_when_rotated', () {
      // La rotación es la acción opcional con penitencia
      final a = arrow('a1', Direction.up, [(0, 0)]);

      a.rotate();

      expect(a.direction, Direction.right);
    });

    test('should_be_equal_by_identity_when_ids_match', () {
      expect(
        arrow('a1', Direction.up, [(0, 0)]),
        arrow('a1', Direction.down, [(5, 5)]),
      );
    });
  });
}
