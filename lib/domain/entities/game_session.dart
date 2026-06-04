import '../states/game_state.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/score.dart';
import 'board.dart';
import 'level.dart';
import 'player.dart';

/// One playthrough of a [Level], and the **aggregate root** for an in-progress
/// game. It ties together the [board] being solved, the moving [player], the
/// current [GameState], and the run's tallies (move count, elapsed time, final
/// score).
///
/// The session owns *coordination and invariants*, not algorithms: it refuses
/// to rotate outside a state that allows it and delegates every lifecycle
/// decision to its [state] (State pattern). Path resolution and scoring live in
/// domain services and are fed back in via [win].
class GameSession {
  final Level level;
  final Board board;
  final Player player;

  GameState _state;
  int _moveCount;
  Duration _elapsed;
  Score? _score;

  GameSession({required this.level})
      : board = level.board,
        player = Player(startCellId: level.board.startCellId),
        _state = const MenuState(),
        _moveCount = 0,
        _elapsed = Duration.zero;

  GameState get state => _state;
  int get moveCount => _moveCount;
  Duration get elapsed => _elapsed;
  Score? get score => _score;

  /// Begin the run (Menu → Playing).
  void begin() => _state = _state.start();

  /// Pause the run (Playing → Paused).
  void pause() => _state = _state.pause();

  /// Resume after a pause (Paused → Playing).
  void resume() => _state = _state.resume();

  /// Rotate an arrow cell, counting it as one move. Only allowed while the
  /// current state permits rotation.
  void rotate(CellId id) {
    if (!_state.canRotate) {
      throw StateError('cannot rotate while in ${_state.name}');
    }
    board.rotateCell(id);
    _moveCount++;
  }

  /// Accumulate elapsed time; ignored unless the state is moving (Playing).
  void tick(Duration delta) {
    if (_state.canMove) _elapsed += delta;
  }

  /// Finish in victory with the computed [score] (Playing → Victory).
  void win(Score score) {
    _state = _state.win();
    _score = score;
  }

  /// Finish in failure (Playing → GameOver).
  void lose() => _state = _state.lose();

  @override
  String toString() =>
      'GameSession(${level.id}, $_state, moves: $_moveCount)';
}
