import 'package:arrow_maze_app/adapters/viewmodels/level_select_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/load_levels_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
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
  group('LevelSelectViewModel', () {
    test('should_expose_levels_when_load_succeeds', () async {
      // Arrange
      final vm = LevelSelectViewModel(_StubLoadLevels(result: [
        UnlockableLevel(buildLevel(), true),
        UnlockableLevel(buildLevel(id: 'L2', number: 2), false),
      ]));

      // Act
      await vm.load();

      // Assert
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNull);
      expect(vm.levels, hasLength(2));
      expect(vm.levels.first.unlocked, isTrue);
      expect(vm.levels.last.unlocked, isFalse);
    });

    test('should_expose_error_when_load_fails', () async {
      // Arrange
      final vm = LevelSelectViewModel(_StubLoadLevels(failing: true));

      // Act
      await vm.load();

      // Assert
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNotNull);
      expect(vm.levels, isEmpty);
    });
  });
}
