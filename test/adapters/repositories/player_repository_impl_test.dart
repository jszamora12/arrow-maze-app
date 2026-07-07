import 'package:arrow_maze_app/adapters/repositories/player_repository_impl.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('PlayerRepositoryImpl', () {
    test('should_return_empty_set_when_nothing_completed', () async {
      final repo = PlayerRepositoryImpl(FakeProgressLocal());

      expect(await repo.completedLevels(), isEmpty);
    });

    test('should_persist_and_read_back_when_level_marked_completed', () async {
      // Arrange
      final local = FakeProgressLocal();
      final repo = PlayerRepositoryImpl(local);

      // Act
      await repo.markCompleted(const LevelId('L1'));
      await repo.markCompleted(const LevelId('L2'));

      // Assert
      final completed = await repo.completedLevels();
      expect(completed, {const LevelId('L1'), const LevelId('L2')});
    });
  });
}
