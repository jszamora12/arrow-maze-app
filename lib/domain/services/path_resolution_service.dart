import '../entities/board.dart';
import '../entities/player.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/traversal.dart';
import 'player_movement_service.dart';

/// Resolves the full path the character would walk from the start cell,
/// following arrows, and reports the outcome.
///
/// This is the puzzle solver consulted when the player presses "Go". It does
/// not re-implement stepping logic; it composes [PlayerMovementService]
/// (injected — DIP), advancing a throwaway [Player] until a terminal result,
/// while detecting cycles so a looping configuration is reported as
/// [PathOutcome.looped] instead of spinning forever.
class PathResolutionService {
  final PlayerMovementService _movement;

  const PathResolutionService(this._movement);

  PathResult resolve(Board board) {
    final player = Player(startCellId: board.startCellId);
    final visited = <CellId>{board.startCellId};

    while (true) {
      final result = _movement.step(board, player);
      switch (result.status) {
        case MoveStatus.reachedExit:
          return PathResult(player.trail, PathOutcome.reachedExit);
        case MoveStatus.blocked:
          return PathResult(player.trail, PathOutcome.blocked);
        case MoveStatus.offBoard:
          return PathResult(player.trail, PathOutcome.offBoard);
        case MoveStatus.moved:
          if (!visited.add(result.to!)) {
            return PathResult(player.trail, PathOutcome.looped);
          }
      }
    }
  }
}
