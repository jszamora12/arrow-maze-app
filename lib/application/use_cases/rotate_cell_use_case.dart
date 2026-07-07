import '../../domain/states/game_state.dart';
import '../commands/rotate_cell_command.dart';
import 'base_use_case.dart';

/// Caso de uso: ejecuta una rotación de celda (patrón **Command**) y devuelve el
/// estado del juego resultante.
///
/// La regla de si se puede rotar la impone la propia [GameSession] (invariante de
/// dominio); este caso de uso solo orquesta: ejecuta el comando y reporta el nuevo
/// estado para que el ViewModel reaccione.
class RotateCellUseCase extends BaseUseCase<RotateCellCommand, GameState> {
  @override
  Future<GameState> run(RotateCellCommand input) async {
    input.execute();
    return input.session.state;
  }
}
