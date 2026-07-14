import 'dart:io';

import 'package:arrow_maze_app/domain/builders/board_from_json_director.dart';
import 'package:arrow_maze_app/domain/builders/json_board_builder.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../solver_support.dart';

/// Fase 4 — valida el nivel 3D empaquetado: que parsea, que construye una
/// SurfaceBoard válida y que existe un orden de disparo que la despeja.
void main() {
  test('should_build_solvable_cube_level_when_loading_cube_01', () {
    final json = File('assets/levels/cube_01.json').readAsStringSync();

    final board = BoardFromJsonDirector(
      JsonBoardBuilder(const CellFactoryProvider()),
    ).construct(json);

    expect(board, isA<SurfaceBoard>());
    final cube = board as SurfaceBoard;
    expect(cube.remainingArrows, greaterThan(0));

    final order = solveCubeClearingOrder(cube);
    expect(order, isNotNull, reason: 'cube_01 debe ser resoluble');
    expect(order!.length, cube.remainingArrows,
        reason: 'el orden debe despejar todas las flechas');
  });
}
