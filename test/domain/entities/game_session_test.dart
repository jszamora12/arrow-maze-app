import 'package:arrow_maze_app/domain/entities/arrow.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/services/arrow_firing_service.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  const firing = ArrowFiringService();

  group('GameSession', () {
    test('should_spend_one_move_when_shot_clears', () {
      // Arrange
      final session = playingSession(board: singleArrowBoard());

      // Act
      final result = session.fire(const ArrowId('a1'), firing);

      // Assert
      expect(result.isCleared, isTrue);
      expect(session.movesUsed, 1);
      expect(session.board.isCleared, isTrue);
    });

    test('should_spend_one_move_even_when_shot_is_blocked', () {
      // Regla central del juego: el intento cuesta, salga o choque
      final session = playingSession(); // a1 bloqueada por a2

      final result = session.fire(const ArrowId('a1'), firing);

      expect(result.isCleared, isFalse);
      expect(session.movesUsed, 1);
      expect(session.board.remainingArrows, 2); // nadie se despejó
    });

    test('should_spend_one_move_when_rotating_as_penance', () {
      // Arrange: la rotación es opcional y cuesta igual que un disparo
      final session = playingSession();

      // Act
      session.rotateArrow(const ArrowId('a1'));

      // Assert
      expect(session.movesUsed, 1);
      expect(
        (session.board.arrowById(const ArrowId('a1')) as Arrow).direction,
        Direction.down, // right → down (horario)
      );
    });

    test('should_refuse_to_fire_when_budget_is_exhausted', () {
      // Arrange: presupuesto de 1, gastado en un choque
      final session = playingSession(moveLimit: 1);
      session.fire(const ArrowId('a1'), firing); // choca y gasta el último

      // Act & Assert
      expect(session.isOutOfMoves, isTrue);
      expect(
        () => session.fire(const ArrowId('a2'), firing),
        throwsStateError,
      );
    });

    test('should_refuse_actions_when_not_playing', () {
      // Arrange: sesión aún en el menú
      final session = GameSession(
        level: buildLevel(),
        board: singleArrowBoard(),
      );

      // Act & Assert
      expect(
        () => session.fire(const ArrowId('a1'), firing),
        throwsStateError,
      );
      expect(
        () => session.rotateArrow(const ArrowId('a1')),
        throwsStateError,
      );
    });

    test('should_transition_to_victory_with_score_when_won', () {
      // Arrange
      final session = playingSession(board: singleArrowBoard());
      session.fire(const ArrowId('a1'), firing);
      const score = Score(points: 900, moves: 1, time: Duration(seconds: 3));

      // Act
      session.win(score);

      // Assert
      expect(session.state, isA<VictoryState>());
      expect(session.score, score);
    });

    test('should_transition_to_game_over_when_lost', () {
      final session = playingSession();

      session.lose();

      expect(session.state, isA<GameOverState>());
    });

    test('should_accumulate_time_only_while_playing_when_ticking', () {
      // Arrange
      final session = playingSession();
      session.tick(const Duration(seconds: 2));

      // Act: en pausa el reloj no corre
      session.pause();
      session.tick(const Duration(seconds: 9));
      session.resume();
      session.tick(const Duration(seconds: 1));

      // Assert
      expect(session.elapsed, const Duration(seconds: 3));
    });

    test('should_report_moves_remaining_when_budget_partially_used', () {
      final session = playingSession(moveLimit: 5);

      session.fire(const ArrowId('a2'), firing); // despeja
      session.fire(const ArrowId('a1'), firing); // ahora sale

      expect(session.movesUsed, 2);
      expect(session.movesRemaining, 3);
      expect(session.isBoardCleared, isTrue);
    });
  });
}
