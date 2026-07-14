import 'package:arrow_maze_app/application/commands/rotate_arrow_command.dart';
import 'package:arrow_maze_app/application/use_cases/rotate_arrow_use_case.dart';
import 'package:arrow_maze_app/domain/entities/arrow.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  final useCase = RotateArrowUseCase();

  group('RotateArrowUseCase (acción opcional con penitencia)', () {
    test('should_rotate_head_and_spend_move_when_budget_remains', () async {
      // Arrange
      final session = playingSession(); // límite 5, a1 apunta right

      // Act
      final state = await useCase
          .execute(RotateArrowCommand(session, const ArrowId('a1')));

      // Assert: la penitencia es el movimiento gastado
      expect(state, isA<PlayingState>());
      expect(session.movesUsed, 1);
      expect(
        (session.board.arrowById(const ArrowId('a1')) as Arrow).direction,
        Direction.down,
      );
    });

    test('should_lose_when_last_move_is_spent_rotating', () async {
      // Arrange: rotar con el último movimiento deja sin presupuesto para
      // disparar — decisión táctica fatal
      final session = playingSession(moveLimit: 1);

      // Act
      final state = await useCase
          .execute(RotateArrowCommand(session, const ArrowId('a1')));

      // Assert
      expect(state, isA<GameOverState>());
    });
  });
}
