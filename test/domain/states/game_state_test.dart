import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MenuState', () {
    test('should_transition_to_playing_when_started', () {
      expect(const MenuState().start(), const PlayingState());
    });

    test('should_throw_when_pausing_from_menu', () {
      expect(
        () => const MenuState().pause(),
        throwsA(isA<InvalidStateTransitionException>()),
      );
    });

    test('should_not_allow_rotation_when_in_menu', () {
      expect(const MenuState().canRotate, isFalse);
    });
  });

  group('PlayingState', () {
    test('should_allow_rotation_and_movement_when_playing', () {
      expect(const PlayingState().canRotate, isTrue);
      expect(const PlayingState().canMove, isTrue);
    });

    test('should_transition_to_paused_when_paused', () {
      expect(const PlayingState().pause(), const PausedState());
    });

    test('should_transition_to_victory_when_won', () {
      expect(const PlayingState().win(), const VictoryState());
    });

    test('should_transition_to_game_over_when_lost', () {
      expect(const PlayingState().lose(), const GameOverState());
    });
  });

  group('PausedState', () {
    test('should_resume_to_playing_when_resumed', () {
      expect(const PausedState().resume(), const PlayingState());
    });

    test('should_throw_when_starting_from_paused', () {
      expect(
        () => const PausedState().start(),
        throwsA(isA<InvalidStateTransitionException>()),
      );
    });
  });

  group('Terminal states', () {
    test('should_be_terminal_when_victory', () {
      expect(const VictoryState().isTerminal, isTrue);
    });

    test('should_be_terminal_when_game_over', () {
      expect(const GameOverState().isTerminal, isTrue);
    });

    test('should_throw_on_any_transition_when_victory', () {
      expect(
        () => const VictoryState().start(),
        throwsA(isA<InvalidStateTransitionException>()),
      );
    });
  });

  group('State equality', () {
    test('should_be_equal_when_same_state_type', () {
      expect(const PlayingState(), const PlayingState());
    });

    test('should_not_be_equal_when_different_state_type', () {
      expect(const PlayingState(), isNot(const PausedState()));
    });
  });
}
