import 'package:arrow_maze_app/application/commands/fire_arrow_command.dart';
import 'package:arrow_maze_app/application/use_cases/fire_arrow_use_case.dart';
import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  final useCase =
      FireArrowUseCase(ScoringService(const MovesAndTimeScoringStrategy()));

  group('FireArrowUseCase', () {
    test('should_win_with_score_when_last_arrow_clears', () async {
      // Arrange: una sola flecha con camino libre
      final session = playingSession(board: singleArrowBoard());

      // Act
      final result = await useCase
          .execute(FireArrowCommand(session, const ArrowId('a1')));

      // Assert: victoria cerrada por el caso de uso, con score calculado
      expect(result.isCleared, isTrue);
      expect(session.state, isA<VictoryState>());
      expect(session.score, isNotNull);
      expect(session.score!.moves, 1);
    });

    test('should_stay_playing_when_arrows_remain_and_budget_left', () async {
      // Arrange: a2 sale pero a1 sigue en el tablero
      final session = playingSession(); // límite 5

      // Act
      final result = await useCase
          .execute(FireArrowCommand(session, const ArrowId('a2')));

      // Assert
      expect(result.isCleared, isTrue);
      expect(session.state, isA<PlayingState>());
      expect(session.movesRemaining, 4);
    });

    test('should_report_blocked_and_spend_move_when_shot_fails', () async {
      // Arrange: a1 está bloqueada por a2
      final session = playingSession();

      // Act
      final result = await useCase
          .execute(FireArrowCommand(session, const ArrowId('a1')));

      // Assert: el intento fallido también cuesta
      expect(result.isCleared, isFalse);
      expect(result.blockedBy, const ArrowId('a2'));
      expect(session.movesUsed, 1);
      expect(session.state, isA<PlayingState>());
    });

    test('should_lose_when_budget_exhausts_with_arrows_left', () async {
      // Arrange: un único movimiento, gastado en un choque
      final session = playingSession(moveLimit: 1);

      // Act
      await useCase.execute(FireArrowCommand(session, const ArrowId('a1')));

      // Assert: derrota por presupuesto agotado
      expect(session.state, isA<GameOverState>());
      expect(session.isOutOfMoves, isTrue);
    });

    test('should_win_when_last_move_clears_the_last_arrow', () async {
      // Arrange: presupuesto exacto para el juego perfecto (2 flechas, 2 tiros)
      final session = playingSession(moveLimit: 2);

      // Act: orden correcto — a2 primero, a1 después
      await useCase.execute(FireArrowCommand(session, const ArrowId('a2')));
      await useCase.execute(FireArrowCommand(session, const ArrowId('a1')));

      // Assert: despejar con el último movimiento es victoria, no derrota
      expect(session.state, isA<VictoryState>());
    });
  });
}
