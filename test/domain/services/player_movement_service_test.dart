import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/entities/player.dart';
import 'package:arrow_maze_app/domain/services/player_movement_service.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/traversal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  const movement = PlayerMovementService();

  group('PlayerMovementService.step', () {
    test('should_move_to_neighbor_when_arrow_points_to_traversable_cell', () {
      // Arrange: a(→) connects to b.
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [arrow('a', Direction.right), arrow('b', Direction.up)]),
        startCellId: id('a'),
      )..connect(id('a'), Direction.right, id('b'));
      final player = Player(startCellId: id('a'));

      // Act
      final result = movement.step(board, player);

      // Assert
      expect(result.status, MoveStatus.moved);
      expect(player.currentCellId, id('b'));
    });

    test('should_report_reached_exit_when_neighbor_is_exit', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [arrow('a', Direction.right), exit('e')]),
        startCellId: id('a'),
      )..connect(id('a'), Direction.right, id('e'));
      final player = Player(startCellId: id('a'));

      final result = movement.step(board, player);

      expect(result.status, MoveStatus.reachedExit);
      expect(player.currentCellId, id('e'));
    });

    test('should_report_blocked_when_neighbor_is_wall', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [arrow('a', Direction.right), wall('w')]),
        startCellId: id('a'),
      )..connect(id('a'), Direction.right, id('w'));
      final player = Player(startCellId: id('a'));

      final result = movement.step(board, player);

      expect(result.status, MoveStatus.blocked);
      expect(player.currentCellId, id('a')); // did not move
    });

    test('should_report_off_board_when_no_edge_in_arrow_direction', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [arrow('a', Direction.up)]),
        startCellId: id('a'),
      );
      final player = Player(startCellId: id('a'));

      final result = movement.step(board, player);

      expect(result.status, MoveStatus.offBoard);
    });

    test('should_report_reached_exit_when_already_on_exit', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [exit('e'), arrow('a', Direction.up)]),
        startCellId: id('e'),
      );
      final player = Player(startCellId: id('e'));

      final result = movement.step(board, player);

      expect(result.status, MoveStatus.reachedExit);
    });
  });
}
