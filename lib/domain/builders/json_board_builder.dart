import '../entities/board.dart';
import '../entities/board_group.dart';
import '../entities/cell.dart';
import '../factories/cell_factory.dart';
import '../value_objects/board_id.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';
import 'board_builder.dart';

/// **Concrete Builder**: construye un [Board] desde datos parseados de un JSON.
///
/// Usa [CellFactoryProvider] internamente para crear cada celda según su tipo
/// (Factory Method), desacoplando el Builder de las clases concretas de celda
/// (OCP). El [BoardFromJsonDirector] llama a [addCell] y [addEdge] en orden
/// para cada entrada del JSON y luego llama a [build].
///
/// Además de la interfaz [BoardBuilder], expone [setMetadata] para que el
/// Director pase el identificador del tablero y la celda inicial, que están
/// en el JSON de nivel pero no forman parte de las celdas individuales.
class JsonBoardBuilder implements BoardBuilder {
  final CellFactoryProvider _factory;

  final List<Cell> _cells = [];
  final Map<CellId, Map<Direction, CellId>> _edges = {};
  BoardId _boardId = const BoardId('board');
  CellId? _startCellId;

  JsonBoardBuilder(this._factory);

  /// Recibe el [BoardId] y la [CellId] de inicio desde el Director.
  void setMetadata(BoardId boardId, CellId startCellId) {
    _boardId = boardId;
    _startCellId = startCellId;
  }

  @override
  void addCell(Map<String, dynamic> data) {
    final cellId = CellId(data['id'] as String);
    final typeStr = data['type'] as String;
    final type = CellType.values.firstWhere((t) => t.value == typeStr);
    final row = data['row'] as int;
    final col = data['col'] as int;
    final dirStr = data['direction'] as String?;
    final dir = dirStr != null
        ? Direction.values.firstWhere((d) => d.value == dirStr)
        : Direction.up;

    _cells.add(_factory.forType(type).create(cellId, Position(row, col), direction: dir));
  }

  @override
  void addEdge(Map<String, dynamic> data) {
    final from = CellId(data['from'] as String);
    final to = CellId(data['to'] as String);
    final dir = Direction.values.firstWhere(
      (d) => d.value == (data['direction'] as String),
    );
    (_edges[from] ??= <Direction, CellId>{})[dir] = to;
  }

  @override
  Board build() {
    final startCellId = _startCellId ??
        (_cells.isNotEmpty ? _cells.first.id : const CellId('start'));

    final root = BoardGroup('root', List.of(_cells));
    final board = Board(id: _boardId, root: root, startCellId: startCellId);

    for (final entry in _edges.entries) {
      for (final edge in entry.value.entries) {
        board.connect(entry.key, edge.key, edge.value);
      }
    }
    return board;
  }

  @override
  void reset() {
    _cells.clear();
    _edges.clear();
    _boardId = const BoardId('board');
    _startCellId = null;
  }
}
