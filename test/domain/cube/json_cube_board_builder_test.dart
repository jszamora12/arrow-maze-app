import 'package:arrow_maze_app/domain/builders/board_from_json_director.dart';
import 'package:arrow_maze_app/domain/builders/json_board_builder.dart';
import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 4 — el Director despacha por `dimension`: layout de cubo → SurfaceBoard,
/// layout plano → Board, sin ramificar en el cliente.
void main() {
  BoardFromJsonDirector director() =>
      BoardFromJsonDirector(JsonBoardBuilder(const CellFactoryProvider()));

  const cubeJson = '''
  {
    "id": "cube-x",
    "dimension": "cube",
    "n": 5,
    "walls": [ { "face": "front", "row": 0, "col": 0 } ],
    "arrows": [
      {
        "id": "a1",
        "color": 3,
        "direction": "right",
        "body": [
          { "face": "front", "row": 2, "col": 2 },
          { "face": "front", "row": 2, "col": 3 }
        ]
      }
    ]
  }
  ''';

  test('should_build_surface_board_when_dimension_is_cube', () {
    final board = director().construct(cubeJson);
    expect(board, isA<SurfaceBoard>());
    final cube = board as SurfaceBoard;
    expect(cube.n, 5);
    expect(cube.remainingArrows, 1);
    expect(cube.isWallAt(const FaceCoord(CubeFace.front, 0, 0)), isTrue);
  });

  test('should_parse_arrow_faces_directions_and_color', () {
    final cube = director().construct(cubeJson) as SurfaceBoard;
    final arrow = cube.arrowById(const ArrowId('a1'));
    expect(arrow.direction, Direction.right);
    expect(arrow.colorIndex, 3);
    expect(arrow.head, const FaceCoord(CubeFace.front, 2, 3));
  });

  test('should_still_build_plain_board_when_no_cube_dimension', () {
    const flatJson = '''
    {
      "id": "flat",
      "cells": [
        { "id": "t-0-0", "type": "floor", "row": 0, "col": 0 },
        { "id": "t-0-1", "type": "floor", "row": 0, "col": 1 }
      ],
      "arrows": [
        {
          "id": "a1",
          "color": 0,
          "direction": "left",
          "body": [ { "row": 0, "col": 1 } ]
        }
      ]
    }
    ''';
    final board = director().construct(flatJson);
    expect(board, isA<Board>());
    expect(board, isNot(isA<SurfaceBoard>()));
  });
}
