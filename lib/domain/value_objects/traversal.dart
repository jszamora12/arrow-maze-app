import 'cell_id.dart';

/// Resultado de un único paso del personaje en movimiento.
enum MoveStatus {
  /// Avanzó a una celda adyacente transitable que no es la salida.
  moved,

  /// Llegó a la celda de salida — el nivel está resuelto.
  reachedExit,

  /// La flecha apunta a una celda no transitable (pared o vacía).
  blocked,

  /// La flecha apunta fuera del tablero (no hay arista en esa dirección).
  offBoard,
}

/// Resultado de resolver el camino completo desde la celda inicial siguiendo flechas.
enum PathOutcome {
  /// El camino llega a la celda de salida — victoria.
  reachedExit,

  /// El camino choca con una pared o celda vacía.
  blocked,

  /// El camino sale del tablero (arista faltante).
  offBoard,

  /// El camino entra en un ciclo y nunca termina — el jugador está atrapado.
  looped,
}

/// Resultado de avanzar al personaje una celda.
class MoveResult {
  final MoveStatus status;

  /// La celda a la que se movió, o `null` si el movimiento no ocurrió
  /// ([MoveStatus.blocked] o [MoveStatus.offBoard]).
  final CellId? to;

  const MoveResult(this.status, [this.to]);

  /// Indica si el personaje realmente cambió de celda.
  bool get didMove =>
      status == MoveStatus.moved || status == MoveStatus.reachedExit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoveResult && other.status == status && other.to == to;

  @override
  int get hashCode => Object.hash(status, to);

  @override
  String toString() => 'MoveResult($status, $to)';
}

/// Resultado de resolver el camino completo: las celdas visitadas y cómo terminó.
class PathResult {
  /// Secuencia de celdas visitadas en orden, incluyendo la celda inicial.
  final List<CellId> path;

  /// Cómo terminó el recorrido.
  final PathOutcome outcome;

  const PathResult(this.path, this.outcome);

  /// Indica si el resultado es una victoria (llegó a la salida).
  bool get isVictory => outcome == PathOutcome.reachedExit;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PathResult) return false;
    if (other.outcome != outcome) return false;
    if (other.path.length != path.length) return false;
    for (var i = 0; i < path.length; i++) {
      if (other.path[i] != path[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(outcome, Object.hashAll(path));

  @override
  String toString() => 'PathResult($outcome, ${path.length} celdas)';
}
