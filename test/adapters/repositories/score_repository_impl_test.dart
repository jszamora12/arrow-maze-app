import 'package:arrow_maze_app/adapters/models/score_data.dart';
import 'package:arrow_maze_app/adapters/repositories/score_repository_impl.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  const levelId = LevelId('L1');
  const score = Score(points: 500, moves: 4, time: Duration(seconds: 20));

  group('ScoreRepositoryImpl', () {
    test('should_save_locally_and_push_remote_when_authenticated', () async {
      // Arrange
      final local = FakeScoreLocal();
      final remote = FakeScoreRemote();
      final repo =
          ScoreRepositoryImpl(local, remote, FakeSession(authenticated: true));

      // Act
      await repo.save(levelId, score);

      // Assert
      expect(local.stored['L1'], hasLength(1));
      expect(remote.submitted, hasLength(1));
      expect(remote.submitted.single.$2, 'L1');
    });

    test('should_save_only_locally_when_anonymous', () async {
      // Arrange
      final local = FakeScoreLocal();
      final remote = FakeScoreRemote();
      final repo =
          ScoreRepositoryImpl(local, remote, FakeSession(authenticated: false));

      // Act
      await repo.save(levelId, score);

      // Assert: sin sesión no se toca la red
      expect(local.stored['L1'], hasLength(1));
      expect(remote.submitted, isEmpty);
    });

    test('should_not_throw_when_remote_push_fails', () async {
      // Arrange: hay sesión pero no hay red
      final local = FakeScoreLocal();
      final repo = ScoreRepositoryImpl(
        local,
        FakeScoreRemote(failing: true),
        FakeSession(authenticated: true),
      );

      // Act & Assert: la partida no se rompe; la marca local sobrevive
      await repo.save(levelId, score);
      expect(local.stored['L1'], hasLength(1));
    });

    test('should_return_best_local_score_when_queried', () async {
      // Arrange
      final local = FakeScoreLocal()
        ..stored['L1'] = [
          const ScoreData(points: 300, moves: 6, timeSeconds: 50),
          const ScoreData(points: 900, moves: 3, timeSeconds: 15),
        ];
      final repo = ScoreRepositoryImpl(
        local,
        FakeScoreRemote(),
        FakeSession(authenticated: false),
      );

      // Act & Assert
      expect((await repo.best(levelId))!.points, 900);
    });

    test('should_use_remote_leaderboard_when_available', () async {
      // Arrange
      final repo = ScoreRepositoryImpl(
        FakeScoreLocal(),
        FakeScoreRemote(leaderboardResponse: const [
          ScoreData(points: 950, moves: 0, timeSeconds: 0),
        ]),
        FakeSession(authenticated: false),
      );

      // Act & Assert
      final board = await repo.leaderboard(levelId);
      expect(board.single.points, 950);
    });

    test('should_fall_back_to_local_scores_when_remote_fails', () async {
      // Arrange
      final local = FakeScoreLocal()
        ..stored['L1'] = [const ScoreData(points: 400, moves: 5, timeSeconds: 30)];
      final repo = ScoreRepositoryImpl(
        local,
        FakeScoreRemote(failing: true),
        FakeSession(authenticated: false),
      );

      // Act & Assert
      final board = await repo.leaderboard(levelId);
      expect(board.single.points, 400);
    });
  });
}
