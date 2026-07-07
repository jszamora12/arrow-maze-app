import 'package:arrow_maze_app/application/commands/rotate_cell_command.dart';
import 'package:arrow_maze_app/application/use_cases/rotate_cell_use_case.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('RotateCellUseCase (Command)', () {
    test('should_rotate_and_return_playing_state_when_playing', () async {
      // Arrange
      final session = playingSession();
      final useCase = RotateCellUseCase();

      // Act
      final state = await useCase.execute(RotateCellCommand(session, cid('a')));

      // Assert
      expect(state, const PlayingState());
      expect(session.moveCount, 1);
    });

    test('should_throw_when_rotating_before_game_begins', () async {
      // Arrange: sesión en Menú (sin begin()).
      final session = GameSession(level: buildLevel(), board: solvedBoard());
      final useCase = RotateCellUseCase();

      // Act & Assert: la GameSession rechaza la rotación fuera de Jugando.
      await expectLater(
        useCase.execute(RotateCellCommand(session, cid('a'))),
        throwsStateError,
      );
      expect(session.moveCount, 0);
    });
  });
}
