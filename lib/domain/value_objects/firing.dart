import 'arrow_id.dart';

/// Cómo terminó el intento de disparar una flecha.
enum FireOutcome {
  /// La flecha salió completa del tablero — se despeja.
  cleared,

  /// La flecha chocó contra otra flecha o una pared — se queda donde estaba.
  blocked,
}

/// Resultado de disparar una flecha (Objeto de Valor inmutable).
///
/// El movimiento se gasta siempre, salga o choque (regla del juego): este VO
/// solo informa el desenlace para que la UI reaccione (despejar con animación
/// o señalar el bloqueo).
class FireResult {
  final ArrowId arrowId;
  final FireOutcome outcome;

  /// La flecha contra la que chocó, o `null` si salió o si chocó con una pared.
  final ArrowId? blockedBy;

  /// `true` si el bloqueo fue contra una pared del tablero.
  final bool blockedByWall;

  const FireResult.cleared(this.arrowId)
      : outcome = FireOutcome.cleared,
        blockedBy = null,
        blockedByWall = false;

  const FireResult.blockedByArrow(this.arrowId, ArrowId this.blockedBy)
      : outcome = FireOutcome.blocked,
        blockedByWall = false;

  const FireResult.blockedByWallAt(this.arrowId)
      : outcome = FireOutcome.blocked,
        blockedBy = null,
        blockedByWall = true;

  bool get isCleared => outcome == FireOutcome.cleared;

  @override
  String toString() => 'FireResult($arrowId, $outcome'
      '${blockedBy != null ? ', bloqueada por $blockedBy' : ''}'
      '${blockedByWall ? ', pared' : ''})';
}
