import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/entities/level.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

Level buildLevel(String levelId) {
  final board = Board(
    root: BoardGroup('b', [arrow('a', Direction.up), exit('e')]),
    startCellId: id('a'),
  );
  return Level(
    id: LevelId(levelId),
    number: 1,
    difficulty: Difficulty.easy,
    board: board,
    config: const LevelConfig(parMoves: 2, basePoints: 1000),
  );
}

void main() {
  group('Level', () {
    test('should_be_equal_when_ids_match', () {
      // Entity identity equality, independent of other fields.
      expect(buildLevel('L1'), buildLevel('L1'));
    });

    test('should_not_be_equal_when_ids_differ', () {
      expect(buildLevel('L1'), isNot(buildLevel('L2')));
    });

    test('should_expose_difficulty_and_config_when_built', () {
      final level = buildLevel('L1');
      expect(level.difficulty, Difficulty.easy);
      expect(level.config.parMoves, 2);
    });
  });
}
