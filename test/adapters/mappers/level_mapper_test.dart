import 'package:arrow_maze_app/adapters/mappers/level_mapper.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('LevelMapper', () {
    test('should_map_all_fields_when_data_is_complete', () {
      // Arrange
      final data = levelData(
        id: 'L3',
        number: 3,
        difficulty: 'hard',
        timeLimitSeconds: 90,
      );

      // Act
      final level = LevelMapper.toDomain(data);

      // Assert
      expect(level.id.value, 'L3');
      expect(level.number, 3);
      expect(level.difficulty, Difficulty.hard);
      expect(level.config.moveLimit, 2);
      expect(level.config.timeLimit, const Duration(seconds: 90));
      expect(level.config.basePoints, LevelMapper.basePoints);
    });

    test('should_take_board_id_from_layout_when_mapping', () {
      // Act: el BoardId viene del Published Language, no del id del nivel
      final level = LevelMapper.toDomain(levelData());

      // Assert
      expect(level.boardId.value, 'board-1');
    });

    test('should_leave_time_limit_null_when_level_is_untimed', () {
      final level = LevelMapper.toDomain(levelData());

      expect(level.config.timeLimit, isNull);
      expect(level.config.isTimed, isFalse);
    });

    test('should_fall_back_to_easy_when_difficulty_is_unknown', () {
      // Un backend más nuevo podría introducir dificultades que esta versión
      // de la app no conoce; degradar a fácil es mejor que crashear.
      final level = LevelMapper.toDomain(levelData(difficulty: 'nightmare'));

      expect(level.difficulty, Difficulty.easy);
    });
  });
}
