import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Direction', () {
    test('should_cycle_up_right_down_left_when_rotating_clockwise', () {
      // Arrange / Act / Assert
      expect(Direction.up.clockwise, Direction.right);
      expect(Direction.right.clockwise, Direction.down);
      expect(Direction.down.clockwise, Direction.left);
      expect(Direction.left.clockwise, Direction.up);
    });

    test('should_cycle_backwards_when_rotating_counter_clockwise', () {
      expect(Direction.up.counterClockwise, Direction.left);
      expect(Direction.left.counterClockwise, Direction.down);
      expect(Direction.down.counterClockwise, Direction.right);
      expect(Direction.right.counterClockwise, Direction.up);
    });

    test('should_return_inverse_direction_when_asking_for_opposite', () {
      expect(Direction.up.opposite, Direction.down);
      expect(Direction.left.opposite, Direction.right);
    });

    test('should_return_original_when_rotating_clockwise_four_times', () {
      // Arrange
      var direction = Direction.up;

      // Act
      for (var i = 0; i < 4; i++) {
        direction = direction.clockwise;
      }

      // Assert
      expect(direction, Direction.up);
    });
  });
}
