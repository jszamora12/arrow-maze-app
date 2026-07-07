import '../../domain/services/scoring_service.dart';
import '../../domain/value_objects/firing.dart';
import '../commands/fire_arrow_command.dart';
import 'base_use_case.dart';

/// Caso de uso central del juego: dispara una flecha (patrón **Command**) y
/// cierra la partida si corresponde.
///
/// Tras el disparo (que siempre gasta un movimiento, salga o choque —
/// invariante de la sesión), este caso de uso aplica la política de cierre:
/// tablero despejado → calcula la puntuación con el servicio de dominio
/// [ScoringService] (contexto del **Strategy**) y transiciona a Victoria;
/// presupuesto agotado con flechas restantes → transiciona a GameOver.
class FireArrowUseCase extends BaseUseCase<FireArrowCommand, FireResult> {
  final ScoringService _scoring;

  FireArrowUseCase(this._scoring);

  @override
  Future<FireResult> run(FireArrowCommand input) async {
    input.execute();
    final session = input.session;

    if (session.isBoardCleared) {
      final score = _scoring.calculate(
        config: session.level.config,
        moves: session.movesUsed,
        elapsed: session.elapsed,
        difficulty: session.level.difficulty,
      );
      session.win(score);
    } else if (session.isOutOfMoves) {
      session.lose();
    }

    return input.result!;
  }
}
