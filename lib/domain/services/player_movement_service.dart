import '../entities/board.dart';
import '../entities/cell.dart';
import '../entities/player.dart';
import '../value_objects/traversal.dart';

/// Moves the player one cell along the board graph.
///
/// Holding the movement logic here, out of the [Player] entity, is the
/// enunciado's SRP example (`PlayerMovementService` is separate from rendering
/// and persistence). One [step] reads the current cell's arrow, follows the
/// matching edge, and reports what happened via a [MoveResult].
class PlayerMovementService {
  const PlayerMovementService();

  /// Advance [player] one cell on [board]. Mutates the player only when the
  /// move actually happens; otherwise reports why it could not.
  MoveResult step(Board board, Player player) {
    final current = board.cellById(player.currentCellId);

    // Already on the exit: nothing to do, the run is solved.
    if (current.isExit) return const MoveResult(MoveStatus.reachedExit);

    // Only arrow cells provide a direction to follow.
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
