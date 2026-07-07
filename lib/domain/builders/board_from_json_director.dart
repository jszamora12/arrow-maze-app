import 'dart:convert';

import '../entities/board.dart';
import '../value_objects/board_id.dart';
import '../value_objects/cell_id.dart';
import 'json_board_builder.dart';

/// **Director** del patrón Builder: orquesta la construcción de un [Board]
/// desde una cadena JSON sin que el código cliente conozca el formato ni el
/// orden de las llamadas al builder.
///
/// El JSON debe tener la forma:
/// ```json
/// {
///   "id": "board-1",
///   "startCellId": "cell-0-0",
///   "cells": [
///     { "id": "cell-0-0", "type": "arrow", "row": 0, "col": 0, "direction": "right" },
///     ...
///   ],
///   "edges": [
///     { "from": "cell-0-0", "direction": "right", "to": "cell-0-1" },
///     ...
///   ]
/// }
/// ```
///
/// El Director sabe el *orden* correcto (metadata → celdas → aristas → build);
/// el [JsonBoardBuilder] (inyectado por DI) sabe *cómo* crear cada pieza.
/// Esto permite cambiar el formato (YAML, CSV) sustituyendo el Director sin
/// tocar el Builder, y viceversa (OCP).
class BoardFromJsonDirector {
  final JsonBoardBuilder _builder;

  BoardFromJsonDirector(this._builder);

  /// Parsea [json] y devuelve el [Board] completamente construido.
  ///
  /// Lanza [FormatException] si el JSON está malformado y [ArgumentError] si
  /// los invariantes del tablero no se cumplen (p.ej. startCellId inválido).
  Board construct(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;

    _builder.reset();

    _builder.setMetadata(
      BoardId(data['id'] as String),
      CellId(data['startCellId'] as String),
    );

    for (final cellData in (data['cells'] as List).cast<Map<String, dynamic>>()) {
      _builder.addCell(cellData);
    }

    for (final edgeData in (data['edges'] as List).cast<Map<String, dynamic>>()) {
      _builder.addEdge(edgeData);
    }

    return _builder.build();
  }
}
