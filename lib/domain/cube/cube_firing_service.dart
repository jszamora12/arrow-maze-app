import '../services/firing_service.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/firing.dart';
import 'face_coord.dart';
import 'surface_board.dart';

/// Servicio de dominio: simula el disparo de una flecha sobre la superficie del
/// cubo (**Opción 1 — "despegue en el borde"**, definida con el usuario).
///
/// Al tocarla, la cabeza avanza en su dirección **dentro de su cara** hasta el
/// borde. Si el camino está libre, la flecha despega al horizonte y se despeja;
/// si topa una pared u otra flecha en ese camino, choca (y gasta el movimiento
/// igual — invariante de la sesión). El cuerpo, aunque serpentee por otras
/// caras, solo sigue el rastro de la cabeza: **no añade colisiones**, y lo que
/// haya en las caras vecinas más allá del borde tampoco bloquea. Es el mismo
/// criterio que el disparo 2D ([ArrowFiringService]), que ignora el propio
/// cuerpo y solo mira el camino hacia la salida.
///
/// Es un servicio (no un método de [CubeArrow]) porque la respuesta depende del
/// estado de *todo* el tablero — una flecha sola no sabe si su camino está libre
/// (mismo doble-despacho DDD que la física 2D).
class CubeFiringService implements FiringService {
  const CubeFiringService();

  @override
  FireResult fire(covariant SurfaceBoard board, ArrowId arrowId) {
    final arrow = board.arrowById(arrowId);
    final face = arrow.head.face;
    final heading = arrow.direction;

    // Celdas ocupadas por LAS DEMÁS flechas (celda → dueña).
    final occupied = <FaceCoord, ArrowId>{};
    for (final other in board.arrows) {
      if (other.id == arrowId) continue;
      for (final cell in other.body) {
        occupied[cell] = other.id;
      }
    }

    var current = arrow.head;
    // Dentro de una cara siempre se llega al borde en ≤ n pasos; el +1 es margen.
    for (var remaining = board.n + 1; remaining > 0; remaining--) {
      final next = board.surface.step(current, heading);

      // Salir de la cara actual = la cabeza despega: el camino estaba libre.
      if (next.coord.face != face) {
        return FireResult.cleared(arrowId);
      }

      final cell = next.coord;
      if (board.isWallAt(cell)) {
        return FireResult.blockedByWallAt(arrowId);
      }
      final blocker = occupied[cell];
      if (blocker != null) {
        return FireResult.blockedByArrow(arrowId, blocker);
      }

      current = cell;
    }

    // Inalcanzable con caras finitas; defensa ante datos corruptos.
    throw StateError('el disparo de $arrowId no alcanzó el borde de su cara');
  }
}
