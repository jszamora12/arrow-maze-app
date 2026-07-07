import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/entities/level.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

GameSession buildSession() {
  final board = Board(
    id: const BoardId('b'),
    root: BoardGroup('b', [arrow('a', Direction.up), exit('e')]),
    startCellId: id('a'),
  );
  final level = Level(
    id: const LevelId('L1'),
    number: 1,
    difficulty: Difficulty.easy,
    boardId: const BoardId('b'),
    config: const LevelConfig(parMoves: 2, basePoints: 1000),
  );
  return GameSession(level: level, board: board);
}

void main() {
  group('GameSession lifecycle', () {
    test('should_begin_in_menu_state_when_created', () {
      expect(buildSession().state, const MenuState());
    });

    test('should_enter_playing_state_when_begun', () {
      final session = buildSession()..begin();
      expect(session.state, const PlayingState());
    });

    test('should_enter_paused_state_when_paused_while_playing', () {
      final session = buildSession()
        ..begin()
        ..pause();
      expect(session.state, const PausedState());
    });

    test('should_return_to_playing_when_resumed', () {
      final session = buildSession()
        ..begin()
        ..pause()
        ..resume();
      expect(session.state, const PlayingState());
    });
  });

  group('GameSession rotation rules', () {
    test('should_throw_when_rotating_before_begin', () {
      final session = buildSession();
      expect(() => session.rotate(id('a')), throwsStateError);
    });

    test('should_increment_move_count_and_rotate_cell_when_playing', () {
      // Arrange
      final session = buildSession()..begin();

      // Act
      session.rotate(id('a'));

      // Assert
      expect(session.moveCount, 1);
      expect(session.board.cellById(id('a')), isNotNull);
    });

    test('should_throw_when_rotating_while_paused', () {
      final session = buildSession()
        ..begin()
        ..pause();
      expect(() => session.rotate(id('a')), throwsStateError);
    });
  });

  group('GameSession outcomes', () {
    test('should_store_score_and_enter_victory_when_won', () {
      // Arrange
      final session = buildSession()..begin();
      const score = Score(points: 900, moves: 1, time: Duration(seconds: 5));

      // Act
      session.win(score);

      // Assert
      expect(session.state, const VictoryState());
      expect(session.score, score);
    });

    test('should_enter_game_over_when_lost', () {
      final session = buildSession()..begin();
      session.lose();
      expect(session.state, const GameOverState());
      expect(session.state.isTerminal, isTrue);
    });
  });

  group('GameSession time', () {
    test('should_accumulate_time_when_playing', () {
      final session = buildSession()..begin();
      session.tick(const Duration(seconds: 3));
      expect(session.elapsed, const Duration(seconds: 3));
    });

    test('should_ignore_time_when_not_playing', () {
      final session = buildSession(); // still in menu
      session.tick(const Duration(seconds: 3));
      expect(session.elapsed, Duration.zero);
    });
  });
}
