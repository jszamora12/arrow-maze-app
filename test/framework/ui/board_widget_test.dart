import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
import 'package:arrow_maze_app/framework/ui/widgets/board_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/support.dart';

void main() {
  Widget host(BoardWidget board) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 300, height: 300, child: board),
          ),
        ),
      );

  group('BoardWidget', () {
    testWidgets('should_support_zoom_and_pan_when_board_is_shown',
        (tester) async {
      // Arrange
      final board = tangledBoard();

      // Act
      await tester.pumpWidget(host(BoardWidget(
        tiles: board.cells,
        arrows: board.arrows,
        onCellTap: (_) {},
        onCellLongPress: (_) {},
      )));

      // Assert: el tablero vive dentro de un InteractiveViewer (pinch/pan)
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(InteractiveViewer),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
    });

    testWidgets('should_map_tap_to_board_position_when_cell_is_touched',
        (tester) async {
      // Arrange: tablero 3x3 en un lienzo de 300x300 → celdas de 100px
      final board = gridBoard(3, 3, [
        arrow('a1', Direction.right, [(1, 1)]),
      ]);
      final taps = <Position>[];

      await tester.pumpWidget(host(BoardWidget(
        tiles: board.cells,
        arrows: board.arrows,
        onCellTap: taps.add,
        onCellLongPress: (_) {},
      )));

      // Act: tap en el centro exacto del lienzo del tablero (el ClipRect
      // envuelve únicamente al CustomPaint del board)
      await tester.tapAt(tester.getCenter(find.byType(ClipRect).last));

      // Assert: el hit-test tradujo el punto a la celda central
      expect(taps, [const Position(1, 1)]);
    });
  });
}
