import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Score', () {
    test('should_be_equal_when_all_fields_match', () {
      const a = Score(points: 100, moves: 5, time: Duration(seconds: 10));
      const b = Score(points: 100, moves: 5, time: Duration(seconds: 10));
      expect(a, b);
    });

    test('should_rank_higher_points_first_when_compared', () {
      // Arrange
      const high = Score(points: 200, moves: 5, time: Duration(seconds: 10));
      const low = Score(points: 100, moves: 5, time: Duration(seconds: 10));
      final scores = [low, high];

      // Act
      scores.sort();

      // Assert
      expect(scores.first, high);
    });

    test('should_break_ties_by_fewer_moves_when_points_equal', () {
      const fewer = Score(points: 100, moves: 3, time: Duration(seconds: 10));
      const more = Score(points: 100, moves: 8, time: Duration(seconds: 10));

      expect(fewer.compareTo(more), lessThan(0));
    });

    test('should_break_ties_by_less_time_when_points_and_moves_equal', () {
      const faster = Score(points: 100, moves: 3, time: Duration(seconds: 5));
      const slower = Score(points: 100, moves: 3, time: Duration(seconds: 9));

      expect(faster.compareTo(slower), lessThan(0));
    });
  });
}
