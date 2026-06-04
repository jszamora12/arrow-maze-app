import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CellId', () {
    test('should_be_equal_when_values_match', () {
      expect(const CellId('a1'), const CellId('a1'));
      expect(const CellId('a1').hashCode, const CellId('a1').hashCode);
    });

    test('should_not_be_equal_when_values_differ', () {
      expect(const CellId('a1'), isNot(const CellId('a2')));
    });

    test('should_be_usable_as_map_key_when_value_equal', () {
      // Arrange
      final map = {const CellId('x'): 42};

      // Act / Assert
      expect(map[const CellId('x')], 42);
    });
  });
}
