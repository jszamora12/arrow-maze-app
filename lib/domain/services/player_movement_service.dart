import '../entities/board.dart';
import '../entities/cell.dart';
import '../entities/player.dart';
import '../value_objects/traversal.dart';

/// Mueve al personaje una celda a lo largo del grafo del tablero.
///
/// Mantener la lógica de movimiento aquí, fuera de la entidad [Player], es el
/// ejemplo de SRP del enunciado (`PlayerMovementService` está separado del
/// renderizado y la persistencia). Un [step] lee la flecha de la celda actual,
/// sigue la arista correspondiente e informa lo que ocurrió mediante un
/// [MoveResult].
class PlayerMovementService {
  const PlayerMovementService();

  /// Avanza al [player] una celda en el [board]. Muta el personaje solo cuando
  /// el movimiento realmente ocurre; de lo contrario informa por qué no pudo.
  MoveResult step(Board board, Player player) {
    final current = board.cellById(player.currentCellId);

    // Ya está en la salida: nada que hacer, el nivel está resuelto.
    if (current.isExit) return const MoveResult(MoveStatus.reachedExit);

    // Solo las celdas de flecha proporcionan una dirección a seguir.
    if (current is! ArrowCell) {
      return const MoveResult(MoveStatus.blocked);
    }

    final next = board.neighbor(player.currentCellId, current.direction);
    if (next == null) return const MoveResult(MoveStatus.offBoard);
    if (!next.isTraversable) return const MoveResult(MoveStatus.blocked);

    player.moveTo(next.id);
    return MoveResult(
      next.isExit ? MoveStatus.reachedExit : MoveStatus.moved,
      next.id,
    );
  }
}
