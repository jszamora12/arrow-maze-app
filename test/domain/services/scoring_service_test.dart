import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const config = LevelConfig(parMoves: 3, basePoints: 1000);

  group('MovesAndTimeScoringStrategy', () {
    const strategy = MovesAndTimeScoringStrategy(
      penaltyPerExtraMove: 50,
      penaltyPerSecond: 5,
    );

    test('should_award_base_points_when_at_par_and_no_time_on_easy', () {
      final score = strategy.score(
        config: config,
        moves: 3,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );
      expect(score.points, 1000);
    });

    test('should_subtract_penalty_when_over_par_moves', () {
      // 2 extra moves * 50 = 100 penalty.
      final score = strategy.score(
        config: config,
        moves: 5,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );
      expect(score.points, 900);
    });

    test('should_subtract_penalty_when_time_elapses', () {
      // 10s * 5 = 50 penalty.
      final score = strategy.score(
        config: config,
        moves: 3,
        elapsed: const Duration(seconds: 10),
        difficulty: Difficulty.easy,
      );
      expect(score.points, 950);
    });

    test('should_apply_difficulty_multiplier_when_hard', () {
      // 1000 * 2.0 = 2000.
      final score = strategy.score(
        config: config,
        moves: 3,
        elapsed: Duration.zero,
        difficulty: Difficulty.hard,
      );
      expect(score.points, 2000);
    });

    test('should_floor_points_at_zero_when_penalties_exceed_base', () {
      final score = strategy.score(
        config: config,
        moves: 100,
        elapsed: const Duration(minutes: 10),
        difficulty: Difficulty.easy,
      );
      expect(score.points, 0);
    });
  });

  group('ScoringService (Strategy context)', () {
    test('should_delegate_to_injected_strategy_when_calculating', () {
      final service = ScoringService(const MovesAndTimeScoringStrategy());
      final score = service.calculate(
        config: config,
        moves: 3,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );
      expect(score.points, 1000);
    });

    test('should_change_result_when_strategy_swapped_at_runtime', () {
      // Arrange: TimeAttack ignores moves entirely.
      final service = ScoringService(const MovesAndTimeScoringStrategy());
      final withMoves = service.calculate(
        config: config,
        moves: 10,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );

      // Act
      service.strategy = const TimeAttackScoringStrategy();
      final timeAttack = service.calculate(
        config: config,
        moves: 10,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );

      // Assert: same inputs, different algorithm, different score.
      expect(withMoves.points, isNot(timeAttack.points));
      expect(timeAttack.points, 1000); // moves ignored, no time
    });
  });
}
