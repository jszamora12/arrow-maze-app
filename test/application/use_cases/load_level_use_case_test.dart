import 'package:arrow_maze_app/application/use_cases/load_level_use_case.dart';
import 'package:arrow_maze_app/domain/builders/board_from_json_director.dart';
import 'package:arrow_maze_app/domain/builders/json_board_builder.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

const _layoutJson = '''
{
  "id": "board-1",
  "startCellId": "c0",
  "cells": [
    {"id": "c0", "type": "arrow", "row": 0, "col": 0, "direction": "right"},
    {"id": "c1", "type": "exit", "row": 0, "col": 1}
  ],
  "edges": [
    {"from": "c0", "direction": "right", "to": "c1"}
  ]
}
''';

LoadLevelUseCase buildUseCase(FakeLevelRepository repo) => LoadLevelUseCase(
      repo,
      BoardFromJsonDirector(JsonBoardBuilder(const CellFactoryProvider())),
    );

void main() {
  group('LoadLevelUseCase', () {
    test('should_build_session_with_board_when_level_exists', () async {
      // Arrange
      final repo = FakeLevelRepository(
        levels: {'L1': buildLevel(id: 'L1')},
        layouts: {'L1': _layoutJson},
      );
      final useCase = buildUseCase(repo);

      // Act
      final session = await useCase.execute(const LevelId('L1'));

      // Assert
      expect(session.level.id, const LevelId('L1'));
      expect(session.board.cellCount, 2);
      expect(session.board.startCellId, cid('c0'));
      expect(session.state, const MenuState()); // inicia en Menú
    });

    test('should_throw_when_level_not_found', () async {
      // Arrange
      final useCase = buildUseCase(FakeLevelRepository());

      // Act & Assert
      await expectLater(
        useCase.execute(const LevelId('missing')),
        throwsStateError,
      );
    });
  });
}
