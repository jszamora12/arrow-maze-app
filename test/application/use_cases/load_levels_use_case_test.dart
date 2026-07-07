import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/load_levels_use_case.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('LoadLevelsUseCase', () {
    test('should_unlock_first_level_and_next_after_completion', () async {
      // Arrange: 3 niveles; el jugador completó solo L1.
      final repo = FakeLevelRepository(
        levels: {
          'L1': buildLevel(id: 'L1', number: 1),
          'L2': buildLevel(id: 'L2', number: 2),
          'L3': buildLevel(id: 'L3', number: 3),
        },
      );
      final players = FakePlayerRepository(completed: {const LevelId('L1')});
      final useCase = LoadLevelsUseCase(repo, players);

      // Act
      final result = await useCase.execute(const NoParams());

      // Assert
      expect(result.map((u) => u.level.number), [1, 2, 3]);
      expect(result[0].unlocked, isTrue); // primero siempre desbloqueado
      expect(result[1].unlocked, isTrue); // L1 completado desbloquea L2
      expect(result[2].unlocked, isFalse); // L2 no completado → L3 bloqueado
    });

    test('should_lock_all_but_first_when_no_progress', () async {
      final repo = FakeLevelRepository(
        levels: {
          'L1': buildLevel(id: 'L1', number: 1),
          'L2': buildLevel(id: 'L2', number: 2),
        },
      );
      final useCase = LoadLevelsUseCase(repo, FakePlayerRepository());

      final result = await useCase.execute(const NoParams());

      expect(result[0].unlocked, isTrue);
      expect(result[1].unlocked, isFalse);
    });
  });
}
