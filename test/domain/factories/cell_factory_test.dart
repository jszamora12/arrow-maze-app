import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pos = Position(0, 0);
  const cid = CellId('c');

  group('Concrete factories (Factory Method)', () {
    test('should_create_arrow_cell_with_given_direction_when_arrow_factory', () {
      final cell = const ArrowCellFactory().create(cid, pos, direction: Direction.down);
      expect(cell, isA<ArrowCell>());
      expect((cell as ArrowCell).direction, Direction.down);
    });

    test('should_default_direction_up_when_not_specified', () {
      final cell = const ArrowCellFactory().create(cid, pos) as ArrowCell;
      expect(cell.direction, Direction.up);
    });

    test('should_create_wall_cell_when_wall_factory', () {
      expect(const WallCellFactory().create(cid, pos), isA<WallCell>());
    });

    test('should_create_empty_cell_when_empty_factory', () {
      expect(const EmptyCellFactory().create(cid, pos), isA<EmptyCell>());
    });

    test('should_create_exit_cell_when_exit_factory', () {
      expect(const ExitCellFactory().create(cid, pos), isA<ExitCell>());
    });
  });

  group('CellFactoryProvider', () {
    const provider = CellFactoryProvider();

    test('should_return_arrow_factory_when_type_is_arrow', () {
      final cell = provider.forType(CellType.arrow).create(cid, pos);
      expect(cell, isA<ArrowCell>());
    });

    test('should_return_matching_product_for_each_type', () {
      expect(provider.forType(CellType.wall).create(cid, pos), isA<WallCell>());
      expect(provider.forType(CellType.empty).create(cid, pos), isA<EmptyCell>());
      expect(provider.forType(CellType.exit).create(cid, pos), isA<ExitCell>());
    });
  });
}
