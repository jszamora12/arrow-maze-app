import '../../domain/ports/i_player_repository.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';
import 'base_use_case.dart';

/// Entrada del caso de uso: el nivel jugado y la puntuación obtenida.
class SubmitScoreInput {
  final LevelId levelId;
  final Score score;
  const SubmitScoreInput(this.levelId, this.score);
}

/// Caso de uso: persiste la puntuación de un nivel y marca el nivel como
/// completado (lo que desbloquea el siguiente).
///
/// Coordina dos puertos por responsabilidades separadas (SRP): [IScoreRepository]
/// para los puntos/leaderboard e [IPlayerRepository] para el progreso/desbloqueo.
class SubmitScoreUseCase extends BaseUseCase<SubmitScoreInput, void> {
  final IScoreRepository _scores;
  final IPlayerRepository _players;

  SubmitScoreUseCase(this._scores, this._players);

  @override
  Future<void> run(SubmitScoreInput input) async {
    await _scores.save(input.levelId, input.score);
    await _players.markCompleted(input.levelId);
  }
}
