import 'package:arrow_maze_app/application/use_cases/load_level_use_case.dart';
import 'package:arrow_maze_app/domain/builders/board_from_json_director.dart';
import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/builders/json_board_builder.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

const _layout = '{"id":"board-1",'
    '"cells":['
    '{"id":"t-0-0","type":"floor","row":0,"col":0},'
    '{"id":"t-0-1","type":"floor","row":0,"col":1},'
    '{"id":"t-0-2","type":"wall","row":0,"col":2}],'
    '"arrows":[{"id":"a1","color":3,"direction":"left",'
    '"body":[{"row":0,"col":1},{"row":0,"col":0}]}]}';

void main() {
  final director =
      BoardFromJsonDirector(JsonBoardBuilder(const CellFactoryProvider()));

  group('LoadLevelUseCase', () {
    test('should_build_session_with_arrows_when_level_exists', () async {
      // Arrange
      final level = buildLevel(id: 'L1');
      final repo = FakeLevelRepository(
        levels: {'L1': level},
        layouts: {'L1': _layout},
      );
      final useCase = LoadLevelUseCase(repo, director);

      // Act
      final session = await useCase.execute(const LevelId('L1'));

      // Assert: tablero construido con tiles, pared y flecha; sesión en Menú
      expect(session.level, level);
      expect((session.board as Board).cellCount, 3);
      expect(session.board.remainingArrows, 1);
      expect((session.board as Board).wallPositions, hasLength(1));
      expect(session.state, isA<MenuState>());
    });

    test('should_throw_when_level_does_not_exist', () async {
      final useCase = LoadLevelUseCase(FakeLevelRepository(), director);

      await expectLater(
        useCase.execute(const LevelId('nope')),
        throwsStateError,
      );
    });
  });
}
