import 'package:arrow_maze_app/adapters/viewmodels/level_select_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/load_levels_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../application/support.dart';

class _StubLoadLevels implements UseCase<NoParams, List<UnlockableLevel>> {
  final List<UnlockableLevel> result;
  final bool failing;

  _StubLoadLevels({this.result = const [], this.failing = false});

  @override
  Future<List<UnlockableLevel>> execute(NoParams input) async {
    if (failing) throw Exception('sin datos');
    return result;
  }
}

void main() {
  const bestScore = Score(points: 800, moves: 3, time: Duration(seconds: 12));

  group('LevelSelectViewModel (journey map)', () {
    test('should_build_nodes_with_state_and_record_when_load_succeeds',
        () async {
      // Arrange: L1 completado con récord, L2 desbloqueado actual, L3 bloqueado
      final players =
          FakePlayerRepository(completed: {const LevelId('L1')});
      final scores = FakeScoreRepository();
      await scores.save(const LevelId('L1'), bestScore);

      final vm = LevelSelectViewModel(
        _StubLoadLevels(result: [
          UnlockableLevel(buildLevel(id: 'L1', number: 1), true),
          UnlockableLevel(buildLevel(id: 'L2', number: 2), true),
          UnlockableLevel(buildLevel(id: 'L3', number: 3), false),
        ]),
        players,
        scores,
      );

      // Act
      await vm.load();

      // Assert
      expect(vm.nodes, hasLength(3));
      expect(vm.nodes[0].completed, isTrue);
      expect(vm.nodes[0].best, bestScore);
      expect(vm.nodes[1].isCurrent, isTrue);
      expect(vm.nodes[1].best, isNull);
      expect(vm.nodes[2].unlocked, isFalse);
      expect(vm.currentIndex, 1);
    });

    test('should_expose_error_when_load_fails', () async {
      // Arrange
      final vm = LevelSelectViewModel(
        _StubLoadLevels(failing: true),
        FakePlayerRepository(),
        FakeScoreRepository(),
      );

      // Act
      await vm.load();

      // Assert
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNotNull);
      expect(vm.nodes, isEmpty);
    });
  });
}
