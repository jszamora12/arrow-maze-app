import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Difficulty', () {
    test('should_expose_increasing_multipliers_when_tier_rises', () {
      expect(Difficulty.easy.scoreMultiplier, lessThan(Difficulty.medium.scoreMultiplier));
      expect(Difficulty.medium.scoreMultiplier, lessThan(Difficulty.hard.scoreMultiplier));
    });

    test('should_keep_points_unchanged_when_difficulty_is_easy', () {
      expect(Difficulty.easy.scoreMultiplier, 1.0);
    });
  });
}
