import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const config = LevelConfig(moveLimit: 10, basePoints: 1000);

  group('MovesAndTimeScoringStrategy', () {
    const strategy = MovesAndTimeScoringStrategy(
      bonusPerRemainingMove: 25,
      penaltyPerSecond: 2,
    );

    test('should_add_bonus_per_remaining_move_when_under_budget', () {
      // Arrange: 6 usados de 10 → 4 sobrantes; 10 s de reloj
      final score = strategy.score(
        config: config,
        moves: 6,
        elapsed: const Duration(seconds: 10),
        difficulty: Difficulty.easy,
      );

      // Assert: 1000 + 4*25 − 10*2 = 1080
      expect(score.points, 1080);
      expect(score.moves, 6);
    });

    test('should_scale_by_multiplier_when_difficulty_is_hard', () {
      final score = strategy.score(
        config: config,
        moves: 6,
        elapsed: const Duration(seconds: 10),
        difficulty: Difficulty.hard,
      );

      // (1000 + 100 − 20) × 2.0
      expect(score.points, 2160);
    });

    test('should_floor_at_zero_when_time_penalty_exceeds_base', () {
      final score = strategy.score(
        config: config,
        moves: 10, // sin bono
        elapsed: const Duration(seconds: 600), // −1200
        difficulty: Difficulty.easy,
      );

      expect(score.points, 0);
    });

    test('should_give_no_bonus_when_budget_fully_spent', () {
      final score = strategy.score(
        config: config,
        moves: 10,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );

      expect(score.points, 1000);
    });
  });

  group('ScoringService (contexto del Strategy)', () {
    test('should_delegate_to_current_strategy_when_calculating', () {
      final service = ScoringService(const MovesAndTimeScoringStrategy());

      final score = service.calculate(
        config: config,
        moves: 10,
        elapsed: Duration.zero,
        difficulty: Difficulty.easy,
      );

      expect(score.points, 1000);
    });

    test('should_change_algorithm_when_strategy_swapped_at_runtime', () {
      // Arrange
      final service = ScoringService(const MovesAndTimeScoringStrategy());
      final before = service.calculate(
        config: config,
        moves: 2, // muchos movimientos sobrantes → bono alto
        elapsed: const Duration(seconds: 30),
        difficulty: Difficulty.easy,
      );

      // Act: TimeAttack ignora los movimientos
      service.strategy = const TimeAttackScoringStrategy();
      final after = service.calculate(
        config: config,
        moves: 2,
        elapsed: const Duration(seconds: 30),
        difficulty: Difficulty.easy,
      );

      // Assert: mismo insumo, puntuaciones distintas → el algoritmo cambió
      expect(before.points, isNot(after.points));
    });
  });
}
