import '../../domain/entities/game_session.dart';
import '../../domain/services/scoring_service.dart';
import '../../domain/value_objects/score.dart';
import '../../domain/value_objects/traversal.dart';
import 'base_use_case.dart';

/// Entrada del caso de uso: la sesión en curso y el resultado del camino resuelto.
class CheckVictoryInput {
  final GameSession session;
  final PathResult path;
  const CheckVictoryInput(this.session, this.path);
}

/// Caso de uso: a partir del [PathResult], cierra la partida con victoria o
/// derrota y, si hubo victoria, calcula y devuelve la puntuación.
///
/// En victoria delega el cálculo al servicio de dominio [ScoringService] (contexto
/// del **Strategy**) y transiciona la sesión a Victoria devolviendo el [Score]; en
/// caso contrario transiciona a GameOver y devuelve `null`.
class CheckVictoryUseCase extends BaseUseCase<CheckVictoryInput, Score?> {
  final ScoringService _scoring;

  CheckVictoryUseCase(this._scoring);

  @override
  Future<Score?> run(CheckVictoryInput input) async {
    final session = input.session;
    if (input.path.isVictory) {
      final score = _scoring.calculate(
        config: session.level.config,
        moves: session.moveCount,
        elapsed: session.elapsed,
        difficulty: session.level.difficulty,
      );
      session.win(score);
      return score;
    }
    session.lose();
    return null;
  }
}
