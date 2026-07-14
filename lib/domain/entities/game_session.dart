import '../services/firing_service.dart';
import '../states/game_state.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/firing.dart';
import '../value_objects/score.dart';
import 'level.dart';
import 'playable_board.dart';

/// Una partida de un [Level] y la **raíz del agregado** para el juego en curso.
///
/// Coordina el [board] que se está despejando, el [GameState] actual (patrón
/// State) y los contadores de la partida. La regla central del juego vive
/// aquí: **cada acción del jugador gasta un movimiento del presupuesto del
/// nivel, tenga éxito o no**; el nivel se gana despejando todas las flechas y
/// se pierde al agotar el presupuesto con flechas aún en el tablero.
///
/// La sesión posee *coordinación e invariantes*, no algoritmos: la física del
/// disparo vive en un [FiringService] (se recibe por parámetro, doble despacho
/// DDD) y la puntuación en ScoringService.
///
/// El tablero es un [PlayableBoard], así que la misma sesión coordina tanto un
/// tablero plano como la superficie de un cubo — la física concreta la aporta el
/// [FiringService] que le pasa el caso de uso (OCP).
class GameSession {
  final Level level;
  final PlayableBoard board;

  GameState _state;
  int _movesUsed;
  Duration _elapsed;
  Score? _score;

  GameSession({required this.level, required this.board})
      : _state = const MenuState(),
        _movesUsed = 0,
        _elapsed = Duration.zero;

  GameState get state => _state;

  /// Movimientos gastados en esta partida.
  int get movesUsed => _movesUsed;

  /// Movimientos que quedan del presupuesto del nivel.
  int get movesRemaining => level.config.moveLimit - _movesUsed;

  Duration get elapsed => _elapsed;

  /// Puntuación final, disponible solo tras despejar el nivel con victoria.
  Score? get score => _score;

  /// `true` cuando no queda ninguna flecha — condición de victoria.
  bool get isBoardCleared => board.isCleared;

  /// `true` cuando el presupuesto se agotó — condición de derrota si quedan flechas.
  bool get isOutOfMoves => movesRemaining <= 0;

  /// Inicia la partida (Menú → Jugando).
  void begin() => _state = _state.start();

  /// Pausa la partida (Jugando → Pausado).
  void pause() => _state = _state.pause();

  /// Reanuda tras una pausa (Pausado → Jugando).
  void resume() => _state = _state.resume();

  /// Dispara la flecha [id]: **gasta 1 movimiento siempre**, salga o choque.
  /// Si sale, la retira del tablero. La física la decide [firing].
  FireResult fire(ArrowId id, FiringService firing) {
    _requirePlayableTurn('disparar');
    _movesUsed++;
    final result = firing.fire(board, id);
    if (result.isCleared) board.removeArrow(id);
    return result;
  }

  /// Acción opcional con penitencia: reorienta la punta de la flecha [id]
  /// 90° horario **gastando 1 movimiento**, igual que un disparo.
  void rotateArrow(ArrowId id) {
    _requirePlayableTurn('rotar');
    _movesUsed++;
    board.arrowById(id).rotate();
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

  void _requirePlayableTurn(String accion) {
    if (!_state.canRotate) {
      throw StateError('no se puede $accion mientras se está en ${_state.name}');
    }
    if (isOutOfMoves) {
      throw StateError('no se puede $accion sin movimientos restantes');
    }
  }

  @override
  String toString() =>
      'GameSession(${level.id}, $_state, usados: $_movesUsed/${level.config.moveLimit})';
}
