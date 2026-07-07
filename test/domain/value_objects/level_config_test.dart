import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LevelConfig', () {
    test('should_be_equal_when_values_match', () {
      const a = LevelConfig(moveLimit: 10, basePoints: 1000);
      const b = LevelConfig(moveLimit: 10, basePoints: 1000);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('should_not_be_equal_when_budget_differs', () {
      const a = LevelConfig(moveLimit: 10, basePoints: 1000);
      const b = LevelConfig(moveLimit: 12, basePoints: 1000);

      expect(a, isNot(b));
    });

    test('should_report_untimed_when_time_limit_is_null', () {
      const config = LevelConfig(moveLimit: 10, basePoints: 1000);

      expect(config.isTimed, isFalse);
    });

    test('should_report_timed_when_time_limit_is_set', () {
      const config = LevelConfig(
        moveLimit: 10,
        basePoints: 1000,
        timeLimit: Duration(seconds: 90),
      );

      expect(config.isTimed, isTrue);
    });
  });
}
