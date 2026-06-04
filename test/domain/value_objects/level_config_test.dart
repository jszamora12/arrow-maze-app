import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LevelConfig', () {
    test('should_report_timed_when_time_limit_present', () {
      const config = LevelConfig(
        parMoves: 3,
        basePoints: 1000,
        timeLimit: Duration(seconds: 30),
      );
      expect(config.isTimed, isTrue);
    });

    test('should_report_untimed_when_no_time_limit', () {
      const config = LevelConfig(parMoves: 3, basePoints: 1000);
      expect(config.isTimed, isFalse);
    });

    test('should_be_equal_when_all_fields_match', () {
      const a = LevelConfig(parMoves: 3, basePoints: 1000);
      const b = LevelConfig(parMoves: 3, basePoints: 1000);
      expect(a, b);
    });
  });
}
