import '../value_objects/arrow_id.dart';
import 'interactive.dart';

/// **Interfaz de costura** entre el ciclo de juego y la geometría concreta del
/// tablero. Permite que [GameSession] coordine una partida sin saber si juega
/// sobre un tablero plano ([Board]) o sobre la superficie de un cubo
/// ([SurfaceBoard]) — el disparo lo resuelve el servicio de física concreto.
///
/// Declara solo lo que el ciclo de vida de la partida necesita, y de forma que
/// el `Board` 2D ya existente lo cumple sin cambiar comportamiento (adoptará
/// `implements PlayableBoard` en la Fase 2, junto al cableado del disparo). Es
/// el punto que abre el sistema a nuevas geometrías sin modificar el núcleo
/// probado (OCP/DIP).
///
/// (Alternativa OCP considerada: generalizar `Board` sobre el tipo de
/// coordenada evitaría dos entidades, pero reescribiría el core 2D ya probado;
/// se prefirió esta costura aditiva por el time-box.)
abstract interface class PlayableBoard {
  /// `true` cuando no queda ninguna flecha — condición de victoria.
  bool get isCleared;

  /// Flechas que aún quedan en el tablero.
  int get remainingArrows;

  /// La flecha [id] como algo interactuable (para la acción de rotar).
  Interactive arrowById(ArrowId id);

  /// Retira una flecha despejada. Solo el ciclo de disparo debe llamarlo.
  void removeArrow(ArrowId id);
}
