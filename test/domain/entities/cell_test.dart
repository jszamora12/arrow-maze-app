import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('Cell (tiles del tablero)', () {
    test('should_host_arrows_when_tile_is_floor', () {
      expect(floor(0, 0).isTraversable, isTrue);
    });

    test('should_block_arrows_when_tile_is_wall', () {
      expect(wall(0, 0).isTraversable, isFalse);
    });

    test('should_be_substitutable_when_treated_as_cell', () {
      // LSP: donde se espera una Cell, cualquier subtipo responde igual
      final List<Cell> tiles = [floor(0, 0), wall(0, 1)];

      expect(tiles.map((t) => t.isTraversable), [true, false]);
      expect(tiles.every((t) => t.cellCount == 1), isTrue);
    });

    test('should_be_equal_by_identity_when_ids_match', () {
      final a = FloorCell(const CellId('x'), const Position(0, 0));
      final b = FloorCell(const CellId('x'), const Position(5, 5));

      expect(a, b); // igualdad de entidad: por id, no por atributos
    });

    test('should_collect_itself_when_asked_as_composite_leaf', () {
      final tile = floor(2, 3);

      expect(tile.collectCells(), [tile]);
    });
  });
}
