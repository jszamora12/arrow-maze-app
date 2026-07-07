import '../../application/commands/fire_arrow_command.dart';
import '../../application/commands/rotate_arrow_command.dart';
import '../../application/use_cases/submit_score_use_case.dart';
import '../../application/use_cases/use_case.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/arrow_id.dart';
import '../../domain/value_objects/firing.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';

/// **Facade** (GoF): una única puerta de entrada a los casos de uso del juego
/// para el GameViewModel.
///
/// El ViewModel deja de conocer los casos de uso, sus tipos de entrada y el
/// patrón Command; conoce operaciones con nombre de dominio. Los decoradores
/// AOP siguen aplicados porque la fachada recibe los casos de uso ya envueltos
/// desde el contenedor de DI.
class GameServiceFacade {
  final UseCase<LevelId, GameSession> _loadLevel;
  final UseCase<FireArrowCommand, FireResult> _fireArrow;
  final UseCase<RotateArrowCommand, GameState> _rotateArrow;
  final UseCase<SubmitScoreInput, void> _submitScore;

  GameServiceFacade({
    required this._loadLevel,
    required this._fireArrow,
    required this._rotateArrow,
    required this._submitScore,
  });

  Future<GameSession> loadLevel(LevelId id) => _loadLevel.execute(id);

  /// Dispara la flecha; gasta un movimiento salga o choque.
  Future<FireResult> fire(GameSession session, ArrowId arrowId) =>
      _fireArrow.execute(FireArrowCommand(session, arrowId));

  /// Acción opcional con penitencia: rota la punta gastando un movimiento.
  Future<GameState> rotate(GameSession session, ArrowId arrowId) =>
      _rotateArrow.execute(RotateArrowCommand(session, arrowId));

  Future<void> submitScore(LevelId levelId, Score score) =>
      _submitScore.execute(SubmitScoreInput(levelId, score));
}
