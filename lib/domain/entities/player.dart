import '../value_objects/cell_id.dart';

/// El personaje sobre el tablero que recorre el camino que el jugador ha trazado.
///
/// "Player" aquí sigue el lenguaje ubicuo del enunciado (su ejemplo de SRP nombra
/// un `PlayerMovementService` que mueve al jugador): es la ficha que se mueve
/// sobre el tablero, distinta de la cuenta del usuario, que es responsabilidad del
/// backend. Es una entidad con un pequeño ciclo de vida mutable — una celda actual
/// y el rastro de celdas visitadas en esta partida — pero no contiene lógica de
/// movimiento; esa pertenece a `PlayerMovementService` (principio SRP).
class Player {
  /// Celda que el personaje ocupa actualmente.
  CellId _currentCellId;

  /// Historial ordenado de celdas visitadas en esta partida.
  final List<CellId> _trail;

  Player({required CellId startCellId})
      : _currentCellId = startCellId,
        _trail = [startCellId];

  /// La celda que el personaje ocupa actualmente.
  CellId get currentCellId => _currentCellId;

  /// Vista inmutable ordenada de las celdas visitadas en esta partida
  /// (incluye la celda inicial).
  List<CellId> get trail => List.unmodifiable(_trail);

  /// Avanza a [cellId], registrándola en el rastro.
  void moveTo(CellId cellId) {
    _currentCellId = cellId;
    _trail.add(cellId);
  }

  /// Regresa al personaje a [startCellId], limpiando el rastro.
  void reset(CellId startCellId) {
    _currentCellId = startCellId;
    _trail
      ..clear()
      ..add(startCellId);
  }

  @override
  String toString() =>
      'Player(en: $_currentCellId, pasos: ${_trail.length})';
}
