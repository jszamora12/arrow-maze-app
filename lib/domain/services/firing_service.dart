import '../entities/playable_board.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/firing.dart';

/// Abstracción de la física del disparo. Permite que [GameSession] dispare sobre
/// cualquier [PlayableBoard] sin conocer su geometría: el tablero plano usa
/// `ArrowFiringService`, la superficie del cubo usa `CubeFiringService`. Es la
/// costura que abre el juego a nuevas físicas sin modificar la sesión (OCP/DIP).
///
/// Cada implementación concreta acepta su propio tipo de tablero (parámetro
/// `covariant`): una sesión 2D siempre trae un `Board` y una 3D un
/// `SurfaceBoard`, así que el emparejamiento es correcto en runtime.
abstract interface class FiringService {
  FireResult fire(PlayableBoard board, ArrowId arrowId);
}
