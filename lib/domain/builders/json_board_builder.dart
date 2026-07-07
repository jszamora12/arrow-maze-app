import '../entities/arrow.dart';
import '../entities/board.dart';
import '../entities/board_group.dart';
import '../entities/cell.dart';
import '../factories/cell_factory.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/board_id.dart';
import '../value_objects/cell_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';
import 'board_builder.dart';

/// **Concrete Builder**: construye un [Board] desde datos parseados de un JSON.
///
/// Usa [CellFactoryProvider] internamente para crear cada tile según su tipo
/// (Factory Method), desacoplando el Builder de las clases concretas de tile
/// (OCP). El Director llama a [addCell] y [addArrow] en orden para cada
/// entrada del JSON y luego llama a [build].
class JsonBoardBuilder implements BoardBuilder {
  final CellFactoryProvider _factory;

  final List<Cell> _cells = [];
  final List<Arrow> _arrows = [];
  BoardId _boardId = const BoardId('board');

  JsonBoardBuilder(this._factory);

  /// Recibe el [BoardId] desde el Director.
  void setMetadata(BoardId boardId) => _boardId = boardId;

  @override
  void addCell(Map<String, dynamic> data) {
    final cellId = CellId(data['id'] as String);
    final typeStr = data['type'] as String;
    final type = CellType.values.firstWhere((t) => t.value == typeStr);
    final row = data['row'] as int;
    final col = data['col'] as int;

    _cells.add(_factory.forType(type).create(cellId, Position(row, col)));
  }

  @override
  void addArrow(Map<String, dynamic> data) {
    final body = (data['body'] as List)
        .cast<Map<String, dynamic>>()
        .map((p) => Position(p['row'] as int, p['col'] as int))
        .toList();
    final direction = Direction.values
        .firstWhere((d) => d.value == (data['direction'] as String));

    _arrows.add(Arrow(
      id: ArrowId(data['id'] as String),
      body: body,
      direction: direction,
      colorIndex: (data['color'] as int?) ?? 0,
    ));
  }

  @override
  Board build() {
    final root = BoardGroup('root', List.of(_cells));
    return Board(id: _boardId, root: root, arrows: List.of(_arrows));
  }

  @override
  void reset() {
    _cells.clear();
    _arrows.clear();
    _boardId = const BoardId('board');
  }
}
