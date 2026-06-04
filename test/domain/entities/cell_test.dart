import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('ArrowCell', () {
    test('should_rotate_arrow_clockwise_when_rotated', () {
      // Arrange
      final cell = arrow('a', Direction.up);

      // Act
      cell.rotate();

      // Assert
      expect(cell.direction, Direction.right);
    });

    test('should_be_traversable_and_interactive_when_arrow', () {
      final cell = arrow('a', Direction.up);
      expect(cell.isTraversable, isTrue);
      expect(cell.isInteractive, isTrue);
      expect(cell.isExit, isFalse);
    });

    test('should_implement_Interactive_when_arrow', () {
      expect(arrow('a', Direction.up), isA<Interactive>());
    });
  });

  group('WallCell', () {
    test('should_block_and_not_interact_when_wall', () {
      final cell = wall('w');
      expect(cell.isTraversable, isFalse);
      expect(cell.isInteractive, isFalse);
    });

    test('should_not_implement_Interactive_when_wall', () {
      expect(wall('w'), isNot(isA<Interactive>()));
    });
  });

  group('ExitCell', () {
    test('should_be_exit_and_traversable_when_exit', () {
      final cell = exit('e');
      expect(cell.isExit, isTrue);
      expect(cell.isTraversable, isTrue);
      expect(cell.isInteractive, isFalse);
    });
  });

  group('EmptyCell', () {
    test('should_not_be_traversable_when_empty', () {
      expect(empty('x').isTraversable, isFalse);
    });
  });

  group('Cell identity', () {
    test('should_be_equal_when_ids_match_regardless_of_subtype', () {
      // Entities are equal by identity, not attributes.
      final a = ArrowCell(const CellId('same'), const Position(0, 0), Direction.up);
      final b = ArrowCell(const CellId('same'), const Position(9, 9), Direction.down);
      expect(a, b);
    });

    test('should_not_be_equal_when_ids_differ', () {
      expect(arrow('a', Direction.up), isNot(arrow('b', Direction.up)));
    });
  });

  group('Cell as Composite leaf', () {
    test('should_count_as_single_cell_when_leaf', () {
      expect(wall('w').cellCount, 1);
    });

    test('should_collect_only_itself_when_leaf', () {
      final cell = wall('w');
      expect(cell.collectCells(), [cell]);
    });
  });

  group('Liskov substitution', () {
    test('should_count_traversable_cells_when_given_mixed_subtypes', () {
      // A function written against the Cell base type works for every subtype.
      final List<Cell> cells = [
        arrow('a', Direction.up),
        wall('w'),
        exit('e'),
        empty('x'),
      ];

      final traversable = cells.where((c) => c.isTraversable).length;

      expect(traversable, 2); // arrow + exit
    });
  });
}
