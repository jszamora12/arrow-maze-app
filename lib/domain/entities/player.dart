import '../value_objects/cell_id.dart';

/// The on-board character that walks the path the player has laid out.
///
/// "Player" here follows the enunciado's ubiquitous language (its SRP example
/// names a `PlayerMovementService` that moves the player): it is the moving
/// token on the board, distinct from the human user account, which is a backend
/// concern. It is an entity with a small mutable lifecycle — a current cell and
/// the trail of cells visited this run — but it holds no movement *logic*; that
/// belongs to `PlayerMovementService` (SRP).
class Player {
  CellId _currentCellId;
  final List<CellId> _trail;

  Player({required CellId startCellId})
      : _currentCellId = startCellId,
        _trail = [startCellId];

  /// The cell the player currently occupies.
  CellId get currentCellId => _currentCellId;

  /// Ordered, immutable view of the cells visited this run (including start).
  List<CellId> get trail => List.unmodifiable(_trail);

  /// Advance onto [cellId], recording it in the trail.
  void moveTo(CellId cellId) {
    _currentCellId = cellId;
    _trail.add(cellId);
  }

  /// Send the player back to [startCellId], clearing the trail.
  void reset(CellId startCellId) {
    _currentCellId = startCellId;
    _trail
      ..clear()
      ..add(startCellId);
  }

  @override
  String toString() => 'Player(at: $_currentCellId, steps: ${_trail.length})';
}
