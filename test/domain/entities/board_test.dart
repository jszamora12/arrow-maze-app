import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('Board construction', () {
    test('should_throw_when_start_cell_not_on_board', () {
      final root = BoardGroup('b', [arrow('a', Direction.up)]);
      expect(
        () => Board(id: const BoardId('b'), root: root, startCellId: id('missing')),
        throwsArgumentError,
      );
    });

    test('should_throw_when_start_cell_not_traversable', () {
      final root = BoardGroup('b', [wall('w')]);
      expect(
        () => Board(id: const BoardId('b'), root: root, startCellId: id('w')),
        throwsArgumentError,
      );
    });

    test('should_count_cells_via_composite_when_built', () {
      final root = BoardGroup('b', [arrow('a', Direction.up), wall('w'), exit('e')]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'));
      expect(board.cellCount, 3);
    });
  });

  group('Board graph edges', () {
    test('should_return_neighbor_when_edge_exists', () {
      // Arrange
      final root = BoardGroup('b', [arrow('a', Direction.right), exit('e')]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'))
        ..connect(id('a'), Direction.right, id('e'));

      // Act
      final neighbor = board.neighbor(id('a'), Direction.right);

      // Assert
      expect(neighbor, isNotNull);
      expect(neighbor!.id, id('e'));
    });

    test('should_return_null_when_no_edge_in_direction', () {
      final root = BoardGroup('b', [arrow('a', Direction.up)]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'));
      expect(board.neighbor(id('a'), Direction.up), isNull);
    });

    test('should_throw_when_connecting_unknown_cell', () {
      final root = BoardGroup('b', [arrow('a', Direction.up)]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'));
      expect(
        () => board.connect(id('a'), Direction.up, id('ghost')),
        throwsArgumentError,
      );
    });
  });

  group('Board cell access', () {
    test('should_throw_when_cell_id_unknown', () {
      final root = BoardGroup('b', [arrow('a', Direction.up)]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'));
      expect(() => board.cellById(id('nope')), throwsArgumentError);
    });

    test('should_rotate_arrow_when_cell_interactive', () {
      // Arrange
      final cell = arrow('a', Direction.up);
      final board = Board(id: const BoardId('b'), root: BoardGroup('b', [cell]), startCellId: id('a'));

      // Act
      board.rotateCell(id('a'));

      // Assert
      expect(cell.direction, Direction.right);
    });

    test('should_throw_state_error_when_rotating_non_interactive_cell', () {
      final root = BoardGroup('b', [arrow('a', Direction.up), wall('w')]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'));
      expect(() => board.rotateCell(id('w')), throwsStateError);
    });

    test('should_list_only_interactive_cells_when_queried', () {
      final root = BoardGroup('b', [arrow('a', Direction.up), wall('w'), exit('e')]);
      final board = Board(id: const BoardId('b'), root: root, startCellId: id('a'));
      expect(board.interactiveCells.length, 1);
      expect(board.interactiveCells.single.id, id('a'));
    });
  });
}
