import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('Level', () {
    test('should_be_equal_when_ids_match', () {
      // Igualdad de entidad, independiente del resto de campos
      expect(buildLevel(id: 'L1'), buildLevel(id: 'L1', number: 9));
    });

    test('should_not_be_equal_when_ids_differ', () {
      expect(buildLevel(id: 'L1'), isNot(buildLevel(id: 'L2')));
    });

    test('should_expose_difficulty_and_move_budget_when_built', () {
      final level = buildLevel(moveLimit: 7);

      expect(level.difficulty, Difficulty.easy);
      expect(level.config.moveLimit, 7);
    });
  });
}
