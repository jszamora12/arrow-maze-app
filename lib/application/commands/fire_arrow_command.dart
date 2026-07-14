import '../../domain/entities/game_session.dart';
import '../../domain/services/arrow_firing_service.dart';
import '../../domain/services/firing_service.dart';
import '../../domain/value_objects/arrow_id.dart';
import '../../domain/value_objects/firing.dart';
import 'command.dart';

/// **Command concreto**: encapsula el disparo de una flecha dentro de una
/// [GameSession]. El receptor es la sesión; la acción es `fire(arrowId)`.
///
/// Objetivar la intención del jugador permite mantener una pila de comandos
/// ejecutados para implementar deshacer sin tocar el caso de uso ni el
/// dominio. Tras [execute], [result] contiene el desenlace del disparo.
class FireArrowCommand implements Command {
  final GameSession session;
  final ArrowId arrowId;
  final FiringService firing;

  /// Desenlace del disparo, disponible después de [execute].
  FireResult? result;

  FireArrowCommand(
    this.session,
    this.arrowId, {
    this.firing = const ArrowFiringService(),
  });

  @override
  void execute() => result = session.fire(arrowId, firing);
}
