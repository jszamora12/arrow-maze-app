import 'package:arrow_maze_app/application/use_cases/check_victory_use_case.dart';
import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/traversal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

ScoringService scoring() => ScoringService(const MovesAndTimeScoringStrategy());

void main() {
  group('CheckVictoryUseCase', () {
    test('should_score_and_enter_victory_when_path_reaches_exit', () async {
      // Arrange
      final session = playingSession();
      const path = PathResult([], PathOutcome.reachedExit);
      final useCase = CheckVictoryUseCase(scoring());

      // Act
      final score = await useCase.execute(CheckVictoryInput(session, path));

      // Assert
      expect(score, isNotNull);
      expect(score!.points, greaterThan(0));
      expect(session.state, const VictoryState());
      expect(session.score, score);
    });

    test('should_return_null_and_enter_game_over_when_path_fails', () async {
      // Arrange
      final session = playingSession();
      const path = PathResult([], PathOutcome.blocked);
      final useCase = CheckVictoryUseCase(scoring());

      // Act
      final score = await useCase.execute(CheckVictoryInput(session, path));

      // Assert
      expect(score, isNull);
      expect(session.state, const GameOverState());
    });
  });
}
