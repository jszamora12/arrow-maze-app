import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/services/arrow_firing_service.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/firing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  const firing = ArrowFiringService();

  group('ArrowFiringService', () {
    test('should_clear_arrow_when_path_to_edge_is_free', () {
      // Arrange
      final board = singleArrowBoard();

      // Act
      final result = firing.fire(board, const ArrowId('a1'));

      // Assert
      expect(result.outcome, FireOutcome.cleared);
    });

    test('should_clear_arrow_through_every_edge_when_direction_varies', () {
      // La salida funciona igual por los cuatro bordes del tablero
      for (final direction in Direction.values) {
        final board = gridBoard(3, 3, [
          arrow('a1', direction, [(1, 1)]),
        ]);

        final result = firing.fire(board, const ArrowId('a1'));

        expect(result.isCleared, isTrue, reason: 'falló hacia $direction');
      }
    });

    test('should_block_arrow_when_another_arrow_crosses_its_path', () {
      // Arrange: a1 (→) tiene a a2 atravesada en la columna 2
      final board = tangledBoard();

      // Act
      final result = firing.fire(board, const ArrowId('a1'));

      // Assert: informa contra quién chocó (para el destello de la UI)
      expect(result.outcome, FireOutcome.blocked);
      expect(result.blockedBy, const ArrowId('a2'));
      expect(result.blockedByWall, isFalse);
    });

    test('should_clear_arrow_when_blocker_was_already_removed', () {
      // Arrange: mismo enredo, pero despejamos a2 primero (el orden importa)
      final board = tangledBoard();
      expect(firing.fire(board, const ArrowId('a2')).isCleared, isTrue);
      board.removeArrow(const ArrowId('a2'));

      // Act & Assert
      expect(firing.fire(board, const ArrowId('a1')).isCleared, isTrue);
    });

    test('should_block_arrow_when_wall_is_in_the_way', () {
      // Arrange: pared en (1,2) delante de la flecha (→) en (1,0)
      final board = Board(
        id: const BoardId('b'),
        root: BoardGroup('grid', [
          floor(1, 0),
          floor(1, 1),
          wall(1, 2),
        ]),
        arrows: [
          arrow('a1', Direction.right, [(1, 0)]),
        ],
      );

      // Act
      final result = firing.fire(board, const ArrowId('a1'));

      // Assert
      expect(result.outcome, FireOutcome.blocked);
      expect(result.blockedByWall, isTrue);
      expect(result.blockedBy, isNull);
    });

    test('should_drag_whole_body_when_firing_long_arrow', () {
      // Arrange: flecha en L de 3 celdas; su traslación rígida cruza (0,1)
      // donde reposa la cola de a2 → bloqueada aunque la cabeza esté libre.
      final board = gridBoard(3, 3, [
        arrow('a1', Direction.up, [(2, 0), (1, 0), (1, 1)]),
        arrow('a2', Direction.right, [(0, 1)]),
      ]);

      // Act
      final result = firing.fire(board, const ArrowId('a1'));

      // Assert
      expect(result.outcome, FireOutcome.blocked);
      expect(result.blockedBy, const ArrowId('a2'));
    });

    test('should_throw_when_arrow_id_is_unknown', () {
      expect(
        () => firing.fire(singleArrowBoard(), const ArrowId('nope')),
        throwsArgumentError,
      );
    });
  });
}
