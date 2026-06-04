import '../entities/board.dart';
import '../entities/player.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/traversal.dart';
import 'player_movement_service.dart';

/// Resuelve el camino completo que el personaje recorrería desde la celda inicial,
/// siguiendo las flechas, e informa el resultado.
///
/// Este es el solucionador de puzzle consultado cuando el jugador presiona "Go".
/// No reimplementa la lógica de pasos; compone [PlayerMovementService]
/// (inyectado — principio DIP), avanzando un [Player] temporal hasta un resultado
/// terminal, mientras detecta ciclos para que una configuración que forma un bucle
/// se reporte como [PathOutcome.looped] en lugar de girar indefinidamente.
class PathResolutionService {
  final PlayerMovementService _movement;

  const PathResolutionService(this._movement);

  /// Resuelve el camino desde la celda inicial del [board].
  PathResult resolve(Board board) {
    // Personaje temporal para simular el recorrido sin afectar la sesión real.
    final player = Player(startCellId: board.startCellId);

    // Conjunto de celdas visitadas para detectar ciclos.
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
          // Si la celda ya fue visitada, hay un ciclo infinito.
          if (!visited.add(result.to!)) {
            return PathResult(player.trail, PathOutcome.looped);
          }
      }
    }
  }
}
