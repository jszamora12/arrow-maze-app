import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Position', () {
    test('should_be_equal_when_row_and_col_match', () {
      expect(const Position(2, 3), const Position(2, 3));
      expect(const Position(2, 3).hashCode, const Position(2, 3).hashCode);
    });

    test('should_not_be_equal_when_coordinates_differ', () {
      expect(const Position(2, 3), isNot(const Position(3, 2)));
    });

    test('should_decrease_row_when_stepping_up', () {
      expect(const Position(2, 2).step(Direction.up), const Position(1, 2));
    });

    test('should_increase_row_when_stepping_down', () {
      expect(const Position(2, 2).step(Direction.down), const Position(3, 2));
    });

    test('should_decrease_col_when_stepping_left', () {
      expect(const Position(2, 2).step(Direction.left), const Position(2, 1));
    });

    test('should_increase_col_when_stepping_right', () {
      expect(const Position(2, 2).step(Direction.right), const Position(2, 3));
    });
  });
}
