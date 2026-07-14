import 'dart:convert';

import '../cube/json_cube_board_builder.dart';
import '../cube/surface_board.dart';
import '../entities/board.dart';
import '../entities/playable_board.dart';
import '../value_objects/board_id.dart';
import 'json_board_builder.dart';

/// **Director** del patrón Builder: orquesta la construcción de un [Board]
/// desde una cadena JSON sin que el código cliente conozca el formato ni el
/// orden de las llamadas al builder.
///
/// El JSON debe tener la forma:
/// ```json
/// {
///   "id": "board-01",
///   "cells": [
///     { "id": "t-0-0", "type": "floor", "row": 0, "col": 0 },
///     ...
///   ],
///   "arrows": [
///     {
///       "id": "a1",
///       "color": 0,
///       "direction": "up",
///       "body": [ { "row": 2, "col": 0 }, { "row": 1, "col": 0 } ]
///     },
///     ...
///   ]
/// }
/// ```
/// El cuerpo de cada flecha va ordenado de cola a cabeza; la última celda es
/// la punta. El Director sabe el *orden* correcto (metadata → tiles → flechas
/// → build); el [JsonBoardBuilder] (inyectado por DI) sabe *cómo* crear cada
/// pieza. Esto permite cambiar el formato sustituyendo el Director sin tocar
/// el Builder, y viceversa (OCP).
/// Un layout con `"dimension": "cube"` en cambio describe la superficie de un
/// cubo (`n`, `walls`, `arrows` con celdas `{face, row, col}`); el Director lo
/// detecta y delega en el [JsonCubeBoardBuilder]. Así la misma entrada del caso
/// de uso carga niveles 2D o 3D sin ramificar en el cliente (OCP).
class BoardFromJsonDirector {
  final JsonBoardBuilder _builder;
  final JsonCubeBoardBuilder _cubeBuilder;

  BoardFromJsonDirector(this._builder, {JsonCubeBoardBuilder? cubeBuilder})
      : _cubeBuilder = cubeBuilder ?? JsonCubeBoardBuilder();

  /// Parsea [json] y devuelve el tablero construido. Es un [Board] plano, salvo
  /// que el layout declare `"dimension": "cube"`, en cuyo caso es una
  /// `SurfaceBoard`.
  ///
  /// Lanza [FormatException] si el JSON está malformado y [ArgumentError] si
  /// los invariantes del tablero no se cumplen (flechas fuera de sitio, solapes,
  /// cuerpos no contiguos).
  PlayableBoard construct(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    if (data['dimension'] == 'cube') return _constructCube(data);
    return _construct2d(data);
  }

  Board _construct2d(Map<String, dynamic> data) {
    _builder.reset();
    _builder.setMetadata(BoardId(data['id'] as String));

    for (final cellData
        in (data['cells'] as List).cast<Map<String, dynamic>>()) {
      _builder.addCell(cellData);
    }

    for (final arrowData
        in (data['arrows'] as List).cast<Map<String, dynamic>>()) {
      _builder.addArrow(arrowData);
    }

    return _builder.build();
  }

  SurfaceBoard _constructCube(Map<String, dynamic> data) {
    _cubeBuilder.reset();
    _cubeBuilder.setMetadata(
        BoardId(data['id'] as String), (data['n'] as int?) ?? 5);

    for (final wall
        in (data['walls'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      _cubeBuilder.addWall(wall);
    }

    for (final arrowData
        in (data['arrows'] as List).cast<Map<String, dynamic>>()) {
      _cubeBuilder.addArrow(arrowData);
    }

    return _cubeBuilder.build();
  }
}
