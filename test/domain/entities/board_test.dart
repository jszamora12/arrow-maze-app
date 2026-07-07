import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('Board (raíz de agregado)', () {
    test('should_index_tiles_and_arrows_when_built', () {
      // Arrange
      final board = tangledBoard();

      // Assert
      expect(board.cellCount, 9);
      expect(board.remainingArrows, 2);
      expect(board.hasTileAt(const Position(0, 0)), isTrue);
      expect(board.hasTileAt(const Position(9, 9)), isFalse);
    });

    test('should_reject_arrow_when_it_rests_outside_the_tiles', () {
      expect(
        () => gridBoard(2, 2, [
          arrow('a1', Direction.up, [(5, 5)]),
        ]),
        throwsArgumentError,
      );
    });

    test('should_reject_arrow_when_it_rests_on_a_wall', () {
      final root = BoardGroup('g', [floor(0, 0), wall(0, 1)]);

      expect(
        () => Board(id: const BoardId('b'), root: root, arrows: [
          arrow('a1', Direction.up, [(0, 1)]),
        ]),
        throwsArgumentError,
      );
    });

    test('should_reject_arrows_when_they_overlap', () {
      expect(
        () => gridBoard(3, 3, [
          arrow('a1', Direction.up, [(1, 1)]),
          arrow('a2', Direction.down, [(1, 1), (1, 2)]),
        ]),
        throwsArgumentError,
      );
    });

    test('should_find_arrow_by_any_body_cell_when_hit_testing', () {
      // Arrange: el tap vale sobre la cabeza o el cuerpo
      final board = tangledBoard();

      // Act & Assert
      expect(board.arrowAt(const Position(2, 2))?.id, const ArrowId('a2'));
      expect(board.arrowAt(const Position(1, 2))?.id, const ArrowId('a2'));
      expect(board.arrowAt(const Position(0, 0)), isNull);
    });

    test('should_report_cleared_when_all_arrows_removed', () {
      // Arrange
      final board = tangledBoard();
      expect(board.isCleared, isFalse);

      // Act
      board.removeArrow(const ArrowId('a1'));
      board.removeArrow(const ArrowId('a2'));

      // Assert
      expect(board.isCleared, isTrue);
      expect(board.remainingArrows, 0);
    });

    test('should_expose_wall_positions_when_asked', () {
      final root = BoardGroup('g', [floor(0, 0), wall(1, 0)]);
      final board = Board(id: const BoardId('b'), root: root);

      expect(board.wallPositions, {const Position(1, 0)});
      expect(board.isWallAt(const Position(1, 0)), isTrue);
    });
  });
}
