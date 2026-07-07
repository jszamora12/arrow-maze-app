import '../../domain/entities/game_session.dart';
import '../../domain/value_objects/cell_id.dart';
import 'command.dart';

/// **Command concreto**: encapsula la rotación de la flecha de una celda dentro
/// de una [GameSession]. El receptor es la sesión; la acción es `rotate(cellId)`.
///
/// Objetivar la intención del jugador (en vez de pasar parámetros sueltos al caso
/// de uso) permite que la Fase 7 mantenga una pila de comandos ejecutados para
/// implementar deshacer/rehacer sin tocar el caso de uso ni el dominio.
class RotateCellCommand implements Command {
  final GameSession session;
  final CellId cellId;

  const RotateCellCommand(this.session, this.cellId);

  @override
  void execute() => session.rotate(cellId);
}
