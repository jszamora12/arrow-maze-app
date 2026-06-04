import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('BoardGroup (Composite)', () {
    test('should_count_zero_when_group_is_empty', () {
      expect(BoardGroup('empty').cellCount, 0);
    });

    test('should_count_children_when_group_holds_cells', () {
      // Arrange
      final group = BoardGroup('row', [
        arrow('a', Direction.up),
        wall('w'),
        exit('e'),
      ]);

      // Act / Assert
      expect(group.cellCount, 3);
    });

    test('should_sum_nested_groups_when_composite_is_nested', () {
      // Arrange: a group of groups, treated uniformly.
      final left = BoardGroup('left', [arrow('a', Direction.up), wall('w')]);
      final right = BoardGroup('right', [exit('e')]);
      final board = BoardGroup('board', [left, right]);

      // Act / Assert
      expect(board.cellCount, 3);
      expect(board.collectCells().length, 3);
    });

    test('should_add_child_when_added', () {
      final group = BoardGroup('g');
      group.add(arrow('a', Direction.up));
      expect(group.cellCount, 1);
    });

    test('should_remove_child_when_removed', () {
      final cell = wall('w');
      final group = BoardGroup('g', [cell]);
      group.remove(cell);
      expect(group.cellCount, 0);
    });
  });
}
