/// Thrown when a transition is requested that the current state forbids.
class InvalidStateTransitionException implements Exception {
  final String message;
  const InvalidStateTransitionException(this.message);

  @override
  String toString() => 'InvalidStateTransitionException: $message';
}

/// **State** pattern for the game's lifecycle.
///
/// Each concrete state decides which transitions are legal and what the session
/// may do while in it ([canRotate], [canMove]). Illegal transitions throw
/// rather than being silently ignored, so misuse surfaces in tests. The
/// `GameSession` delegates behaviour to its current state instead of branching
/// on an enum, which keeps adding a new state closed for modification (OCP).
///
/// Lifecycle: Menu →(start)→ Playing ⇄(pause/resume) Paused, and from Playing
/// either →(win)→ Victory or →(lose)→ GameOver (both terminal).
abstract class GameState {
  const GameState();

  String get name;
  bool get canRotate;
  bool get canMove;
  bool get isTerminal;

  GameState start() => _reject('start');
  GameState pause() => _reject('pause');
  GameState resume() => _reject('resume');
  GameState win() => _reject('win');
  GameState lose() => _reject('lose');

  Never _reject(String action) =>
      throw InvalidStateTransitionException('cannot "$action" from $name');

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => name;
}

/// At a menu, no level in progress. The only way out is to start playing.
class MenuState extends GameState {
  const MenuState();

  @override
  String get name => 'Menu';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => false;

  @override
  GameState start() => const PlayingState();
}

/// Actively playing: the player may rotate arrows and the character may move.
class PlayingState extends GameState {
  const PlayingState();

  @override
  String get name => 'Playing';
  @override
  bool get canRotate => true;
  @override
  bool get canMove => true;
  @override
  bool get isTerminal => false;

  @override
  GameState pause() => const PausedState();
  @override
  GameState win() => const VictoryState();
  @override
  GameState lose() => const GameOverState();
}

/// Paused: frozen, no rotation or movement, until resumed.
class PausedState extends GameState {
  const PausedState();

  @override
  String get name => 'Paused';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => false;

  @override
  GameState resume() => const PlayingState();
}

/// Terminal: the level was solved.
class VictoryState extends GameState {
  const VictoryState();

  @override
  String get name => 'Victory';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => true;
}

/// Terminal: the run failed (stuck or out of time).
class GameOverState extends GameState {
  const GameOverState();

  @override
  String get name => 'GameOver';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => true;
}
