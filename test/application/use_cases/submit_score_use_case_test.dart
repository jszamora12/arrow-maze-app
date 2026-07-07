import 'package:arrow_maze_app/application/use_cases/submit_score_use_case.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('SubmitScoreUseCase', () {
    test('should_save_score_and_mark_level_completed', () async {
      // Arrange
      final scores = FakeScoreRepository();
      final players = FakePlayerRepository();
      final useCase = SubmitScoreUseCase(scores, players);
      const levelId = LevelId('L1');
      const score = Score(points: 900, moves: 1, time: Duration(seconds: 5));

      // Act
      await useCase.execute(const SubmitScoreInput(levelId, score));

      // Assert
      expect(scores.saved, [(levelId, score)]);
      expect(players.marked, [levelId]);
    });
  });
}
