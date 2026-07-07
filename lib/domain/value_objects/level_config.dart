/// Parámetros de configuración de un nivel que controlan la puntuación y las
/// condiciones de victoria/derrota.
///
/// Se mantiene como Objeto de Valor separado de la entidad [Level] para que
/// las estrategias de puntuación dependan solo de estos números y no del
/// tablero completo (principios ISP y DIP). [moveLimit] es el presupuesto de
/// movimientos del nivel: cada acción del jugador (disparo o rotación) gasta
/// uno, tenga éxito o no; agotarlo con flechas en el tablero es derrota.
/// [timeLimit] es opcional y solo presiona la puntuación (no causa derrota).
class LevelConfig {
  /// Presupuesto de movimientos del nivel (condición de derrota al agotarse).
  final int moveLimit;

  /// Tiempo de referencia opcional; si es nulo, el tiempo solo afecta el score.
  final Duration? timeLimit;

  /// Puntos base que se otorgan antes de bonos y penalizaciones.
  final int basePoints;

  const LevelConfig({
    required this.moveLimit,
    required this.basePoints,
    this.timeLimit,
  });

  /// Indica si el nivel declara tiempo de referencia.
  bool get isTimed => timeLimit != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LevelConfig &&
          other.moveLimit == moveLimit &&
          other.timeLimit == timeLimit &&
          other.basePoints == basePoints;

  @override
  int get hashCode => Object.hash(moveLimit, timeLimit, basePoints);

  @override
  String toString() =>
      'LevelConfig(límite: $moveLimit, base: $basePoints, tiempo: $timeLimit)';
}
