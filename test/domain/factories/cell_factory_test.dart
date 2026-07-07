import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const provider = CellFactoryProvider();
  const id = CellId('t');
  const position = Position(1, 2);

  group('CellFactory (Factory Method)', () {
    test('should_create_floor_when_type_is_floor', () {
      final cell = provider.forType(CellType.floor).create(id, position);

      expect(cell, isA<FloorCell>());
      expect(cell.isTraversable, isTrue);
      expect(cell.position, position);
    });

    test('should_create_wall_when_type_is_wall', () {
      final cell = provider.forType(CellType.wall).create(id, position);

      expect(cell, isA<WallCell>());
      expect(cell.isTraversable, isFalse);
    });

    test('should_map_every_declared_type_when_provider_is_asked', () {
      // OCP: cada tipo declarado tiene fábrica; añadir uno nuevo no toca esto
      for (final type in CellType.values) {
        expect(provider.forType(type).create(id, position), isA<Cell>());
      }
    });
  });
}
