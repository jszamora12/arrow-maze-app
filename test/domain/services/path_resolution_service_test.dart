import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/services/path_resolution_service.dart';
import 'package:arrow_maze_app/domain/services/player_movement_service.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/traversal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  const service = PathResolutionService(PlayerMovementService());

  group('PathResolutionService.resolve', () {
    test('should_reach_exit_when_arrows_lead_to_exit', () {
      // Arrange: a(→) b(→) e   — a straight solved path.
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [
          arrow('a', Direction.right),
          arrow('b', Direction.right),
          exit('e'),
        ]),
        startCellId: id('a'),
      )
        ..connect(id('a'), Direction.right, id('b'))
        ..connect(id('b'), Direction.right, id('e'));

      // Act
      final result = service.resolve(board);

      // Assert
      expect(result.outcome, PathOutcome.reachedExit);
      expect(result.isVictory, isTrue);
      expect(result.path, [id('a'), id('b'), id('e')]);
    });

    test('should_report_blocked_when_path_runs_into_wall', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [arrow('a', Direction.right), wall('w')]),
        startCellId: id('a'),
      )..connect(id('a'), Direction.right, id('w'));

      final result = service.resolve(board);

      expect(result.outcome, PathOutcome.blocked);
      expect(result.path, [id('a')]);
    });

    test('should_report_off_board_when_arrow_points_off_the_board', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [arrow('a', Direction.up)]),
        startCellId: id('a'),
      );

      final result = service.resolve(board);

      expect(result.outcome, PathOutcome.offBoard);
    });

    test('should_report_looped_when_arrows_form_a_cycle', () {
      // a(→) b(←) a  — a two-cell cycle that never reaches an exit.
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [
          arrow('a', Direction.right),
          arrow('b', Direction.left),
        ]),
        startCellId: id('a'),
      )
        ..connect(id('a'), Direction.right, id('b'))
        ..connect(id('b'), Direction.left, id('a'));

      final result = service.resolve(board);

      expect(result.outcome, PathOutcome.looped);
    });

    test('should_reach_exit_immediately_when_start_is_exit', () {
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('b', [exit('e')]),
        startCellId: id('e'),
      );

      final result = service.resolve(board);

      expect(result.outcome, PathOutcome.reachedExit);
      expect(result.path, [id('e')]);
    });
  });
}
