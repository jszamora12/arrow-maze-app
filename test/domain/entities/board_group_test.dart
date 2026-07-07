import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('BoardGroup (Composite)', () {
    test('should_count_zero_when_group_is_empty', () {
      expect(BoardGroup('empty').cellCount, 0);
    });

    test('should_count_children_when_group_holds_tiles', () {
      // Arrange
      final group = BoardGroup('row', [floor(0, 0), wall(0, 1), floor(0, 2)]);

      // Act / Assert
      expect(group.cellCount, 3);
    });

    test('should_sum_nested_groups_when_composite_is_nested', () {
      // Arrange: un grupo de grupos, tratados uniformemente
      final left = BoardGroup('left', [floor(0, 0), floor(0, 1)]);
      final right = BoardGroup('right', [wall(0, 2)]);
      final board = BoardGroup('board', [left, right]);

      // Act / Assert
      expect(board.cellCount, 3);
      expect(board.collectCells(), hasLength(3));
    });

    test('should_add_child_when_added', () {
      final group = BoardGroup('g');

      group.add(floor(0, 0));

      expect(group.cellCount, 1);
    });

    test('should_remove_child_when_removed', () {
      final tile = floor(0, 0);
      final group = BoardGroup('g', [tile]);

      group.remove(tile);

      expect(group.cellCount, 0);
    });
  });
}
