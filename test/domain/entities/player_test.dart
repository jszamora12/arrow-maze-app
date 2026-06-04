import 'package:arrow_maze_app/domain/entities/player.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Player', () {
    test('should_start_at_start_cell_with_single_step_trail', () {
      final player = Player(startCellId: const CellId('s'));
      expect(player.currentCellId, const CellId('s'));
      expect(player.trail, [const CellId('s')]);
    });

    test('should_append_to_trail_when_moving', () {
      // Arrange
      final player = Player(startCellId: const CellId('s'));

      // Act
      player.moveTo(const CellId('a'));
      player.moveTo(const CellId('b'));

      // Assert
      expect(player.currentCellId, const CellId('b'));
      expect(player.trail, [const CellId('s'), const CellId('a'), const CellId('b')]);
    });

    test('should_reset_to_start_and_clear_trail_when_reset', () {
      final player = Player(startCellId: const CellId('s'))
        ..moveTo(const CellId('a'));

      player.reset(const CellId('s'));

      expect(player.currentCellId, const CellId('s'));
      expect(player.trail, [const CellId('s')]);
    });

    test('should_expose_unmodifiable_trail_when_accessed', () {
      final player = Player(startCellId: const CellId('s'));
      expect(
        () => player.trail.add(const CellId('x')),
        throwsUnsupportedError,
      );
    });
  });
}
