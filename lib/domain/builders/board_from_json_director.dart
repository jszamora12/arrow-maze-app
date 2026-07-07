import 'dart:convert';

import '../entities/board.dart';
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
class BoardFromJsonDirector {
  final JsonBoardBuilder _builder;

  BoardFromJsonDirector(this._builder);

  /// Parsea [json] y devuelve el [Board] completamente construido.
  ///
  /// Lanza [FormatException] si el JSON está malformado y [ArgumentError] si
  /// los invariantes del tablero no se cumplen (flechas fuera de los tiles,
  /// solapes, cuerpos no contiguos).
  Board construct(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;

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
}
