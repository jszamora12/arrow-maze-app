import '../../domain/entities/game_session.dart';
import '../../domain/value_objects/arrow_id.dart';
import 'command.dart';

/// **Command concreto** de la acción opcional con penitencia: reorientar la
/// punta de una flecha 90° horario gastando un movimiento del presupuesto,
/// igual que un disparo.
class RotateArrowCommand implements Command {
  final GameSession session;
  final ArrowId arrowId;

  const RotateArrowCommand(this.session, this.arrowId);

  @override
  void execute() => session.rotateArrow(arrowId);
}
