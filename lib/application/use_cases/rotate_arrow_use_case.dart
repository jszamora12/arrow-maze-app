import '../../domain/states/game_state.dart';
import '../commands/rotate_arrow_command.dart';
import 'base_use_case.dart';

/// Caso de uso de la acción opcional con penitencia: rota la punta de una
/// flecha gastando un movimiento (patrón **Command**) y devuelve el estado
/// resultante.
///
/// La penitencia hace que rotar sea una decisión táctica: si el último
/// movimiento del presupuesto se gasta en rotar, la partida se pierde ahí
/// mismo (no queda presupuesto para disparar).
class RotateArrowUseCase extends BaseUseCase<RotateArrowCommand, GameState> {
  @override
  Future<GameState> run(RotateArrowCommand input) async {
    input.execute();
    final session = input.session;

    if (session.isOutOfMoves && !session.isBoardCleared) {
      session.lose();
    }

    return session.state;
  }
}
