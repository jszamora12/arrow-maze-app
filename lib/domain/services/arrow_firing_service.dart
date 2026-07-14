import '../entities/board.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/firing.dart';
import '../value_objects/position.dart';
import 'firing_service.dart';

/// Servicio de dominio: simula el disparo de una flecha.
///
/// Al tocarla, la flecha se traslada **rígidamente** (todo el cuerpo como un
/// bloque) en la dirección de su punta, un paso a la vez. Sale despejada si en
/// ningún paso pisa otra flecha ni una pared y termina completamente fuera de
/// los tiles del tablero; choca en el primer contacto.
///
/// Es un servicio (no un método de [Arrow]) porque la respuesta depende del
/// estado de *todo* el tablero — una flecha sola no puede saber si su camino
/// está libre (invariante de colección, mismo criterio DDD que el ranking del
/// backend).
class ArrowFiringService implements FiringService {
  const ArrowFiringService();

  @override
  FireResult fire(covariant Board board, ArrowId arrowId) {
    final arrow = board.arrowById(arrowId);

    // Celdas ocupadas por las demás flechas (posición → dueña).
    final occupied = <Position, ArrowId>{};
    for (final other in board.arrows) {
      if (other.id == arrowId) continue;
      for (final pos in other.body) {
        occupied[pos] = other.id;
      }
    }
    final walls = board.wallPositions;

    // Cota superior de pasos: diagonal del contenido + largo de la flecha.
    // Pasada esa distancia, el cuerpo ya no puede pisar ningún tile.
    final maxSteps = board.cellCount + arrow.length + 2;

    for (var step = 1; step <= maxSteps; step++) {
      final moved = arrow.translatedBody(step);

      for (final pos in moved) {
        final blocker = occupied[pos];
        if (blocker != null) {
          return FireResult.blockedByArrow(arrowId, blocker);
        }
        if (walls.contains(pos)) {
          return FireResult.blockedByWallAt(arrowId);
        }
      }

      // ¿Salió por completo? Ninguna celda del cuerpo pisa ya un tile.
      if (moved.every((pos) => !board.hasTileAt(pos))) {
        return FireResult.cleared(arrowId);
      }
    }

    // Inalcanzable con tableros finitos; defensa ante datos corruptos.
    throw StateError('el disparo de $arrowId no terminó en $maxSteps pasos');
  }
}
