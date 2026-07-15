import 'dart:convert';

import '../../domain/entities/level.dart';
import '../../domain/value_objects/board_id.dart';
import '../../domain/value_objects/difficulty.dart';
import '../../domain/value_objects/level_config.dart';
import '../../domain/value_objects/level_id.dart';
import '../models/level_data.dart';

/// Traduce entre [LevelData] (contrato HTTP/caché) y la entidad [Level].
///
/// Vive en Adapters: es la única pieza que conoce ambos mundos, de modo que
/// ni el dominio sabe de JSON ni los gateways saben de entidades.
class LevelMapper {
  /// El backend no publica puntos base por nivel: la recompensa es fija y la
  /// dificultad ya escala el resultado vía Difficulty.scoreMultiplier.
  static const int basePoints = 1000;

  static Level toDomain(LevelData data) {
    // El BoardId real vive dentro del layout (Published Language del backend).
    final layout = jsonDecode(data.layoutJson) as Map<String, dynamic>;
    return Level(
      id: LevelId(data.id),
      number: data.number,
      difficulty: Difficulty.values.firstWhere(
        (d) => d.name == data.difficulty,
        orElse: () => Difficulty.easy,
      ),
      boardId: BoardId(layout['id'] as String),
      config: LevelConfig(
        // El contrato HTTP conserva el nombre histórico parMoves; en el
        // dominio es el presupuesto de movimientos del nivel.
        moveLimit: data.parMoves,
        basePoints: basePoints,
        timeLimit: data.timeLimitSeconds != null
            ? Duration(seconds: data.timeLimitSeconds!)
            : null,
      ),
      // El layout declara su geometría; un cubo lo marca con dimension: "cube".
      is3d: layout['dimension'] == 'cube',
    );
  }
}
