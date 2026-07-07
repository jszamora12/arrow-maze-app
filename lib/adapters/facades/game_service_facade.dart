import '../../application/commands/rotate_cell_command.dart';
import '../../application/use_cases/check_victory_use_case.dart';
import '../../application/use_cases/submit_score_use_case.dart';
import '../../application/use_cases/use_case.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/cell_id.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';
import '../../domain/value_objects/traversal.dart';

/// **Facade** (GoF): una única puerta de entrada a los casos de uso del juego
/// para el GameViewModel.
///
/// El ViewModel deja de conocer cinco casos de uso, sus tipos de entrada y el
/// patrón Command; conoce cinco operaciones con nombre de dominio. Los
/// decoradores AOP siguen aplicados porque la fachada recibe los casos de uso
/// ya envueltos desde el contenedor de DI.
class GameServiceFacade {
  final UseCase<LevelId, GameSession> _loadLevel;
  final UseCase<RotateCellCommand, GameState> _rotateCell;
  final UseCase<GameSession, PathResult> _resolvePath;
  final UseCase<CheckVictoryInput, Score?> _checkVictory;
  final UseCase<SubmitScoreInput, void> _submitScore;

  GameServiceFacade({
    required this._loadLevel,
    required this._rotateCell,
    required this._resolvePath,
    required this._checkVictory,
    required this._submitScore,
  });

  Future<GameSession> loadLevel(LevelId id) => _loadLevel.execute(id);

  Future<GameState> rotate(GameSession session, CellId cellId) =>
      _rotateCell.execute(RotateCellCommand(session, cellId));

  Future<PathResult> resolvePath(GameSession session) =>
      _resolvePath.execute(session);

  Future<Score?> checkVictory(GameSession session, PathResult path) =>
      _checkVictory.execute(CheckVictoryInput(session, path));

  Future<void> submitScore(LevelId levelId, Score score) =>
      _submitScore.execute(SubmitScoreInput(levelId, score));
}
