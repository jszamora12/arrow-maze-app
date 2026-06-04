import '../states/game_state.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/score.dart';
import 'board.dart';
import 'level.dart';
import 'player.dart';

/// Una partida de un [Level] y la **raíz del agregado** para el juego en curso.
/// Vincula el [board] que se está resolviendo, el [player] en movimiento, el
/// [GameState] actual y los contadores de la partida (movimientos, tiempo
/// transcurrido, puntuación final).
///
/// La sesión posee *coordinación e invariantes*, no algoritmos: prohíbe rotar
/// fuera de un estado que lo permita y delega cada decisión de ciclo de vida a
/// su [state] (patrón State). La resolución de camino y la puntuación viven en
/// servicios de dominio y se devuelven a través de [win].
class GameSession {
  final Level level;
  final Board board;
  final Player player;

  /// Estado actual del ciclo de vida del juego (patrón State).
  GameState _state;

  /// Número de rotaciones de celda realizadas en esta partida.
  int _moveCount;

  /// Tiempo transcurrido desde que comenzó la partida.
  Duration _elapsed;

  /// Puntuación final, disponible solo tras completar el nivel con victoria.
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

  /// Inicia la partida (Menú → Jugando).
  void begin() => _state = _state.start();

  /// Pausa la partida (Jugando → Pausado).
  void pause() => _state = _state.pause();

  /// Reanuda tras una pausa (Pausado → Jugando).
  void resume() => _state = _state.resume();

  /// Rota una celda de flecha, contándolo como un movimiento. Solo permitido
  /// mientras el estado actual permita la rotación.
  void rotate(CellId id) {
    if (!_state.canRotate) {
      throw StateError('no se puede rotar mientras se está en ${_state.name}');
    }
    board.rotateCell(id);
    _moveCount++;
  }

  /// Acumula el tiempo transcurrido; se ignora si el estado no es Jugando.
  void tick(Duration delta) {
    if (_state.canMove) _elapsed += delta;
  }

  /// Termina con victoria registrando la [score] calculada (Jugando → Victoria).
  void win(Score score) {
    _state = _state.win();
    _score = score;
  }

  /// Termina con derrota (Jugando → GameOver).
  void lose() => _state = _state.lose();

  @override
  String toString() =>
      'GameSession(${level.id}, $_state, movimientos: $_moveCount)';
}
