/// Parámetros de configuración de un nivel que controlan la puntuación y las
/// condiciones de victoria/derrota.
///
/// Se mantiene como Objeto de Valor separado de la entidad [Level] para que las
/// estrategias de puntuación dependan solo de estos números y no del grafo
/// completo del nivel (principios ISP y DIP). [parMoves] es el número objetivo
/// de movimientos definido por el diseñador, [timeLimit] es opcional (solo los
/// niveles avanzados tienen tiempo límite, según el enunciado) y [basePoints]
/// es la recompensa antes de aplicar penalizaciones.
class LevelConfig {
  /// Número de movimientos ideal definido por el diseñador del nivel.
  final int parMoves;

  /// Tiempo límite opcional; si es nulo, el nivel no tiene restricción de tiempo.
  final Duration? timeLimit;

  /// Puntos base que se otorgan antes de descontar penalizaciones.
  final int basePoints;

  const LevelConfig({
    required this.parMoves,
    required this.basePoints,
    this.timeLimit,
  });

  /// Indica si el nivel tiene restricción de tiempo.
  bool get isTimed => timeLimit != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LevelConfig &&
          other.parMoves == parMoves &&
          other.timeLimit == timeLimit &&
          other.basePoints == basePoints;

  @override
  int get hashCode => Object.hash(parMoves, timeLimit, basePoints);

  @override
  String toString() =>
      'LevelConfig(par: $parMoves, base: $basePoints, límite: $timeLimit)';
}
