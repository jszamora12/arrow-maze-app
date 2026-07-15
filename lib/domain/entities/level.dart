import '../value_objects/board_id.dart';
import '../value_objects/difficulty.dart';
import '../value_objects/level_config.dart';
import '../value_objects/level_id.dart';

/// Un nivel diseñado: su diseño de tablero más las reglas que lo puntúan y lo acotan.
///
/// Entidad identificada por [LevelId]. Posee el diseño del [board] (el Composite +
/// grafo que el jugador resolverá), su nivel de [difficulty] y su [config]
/// (par de movimientos, límite de tiempo opcional, puntos base). [number] es el
/// orden base-1 usado para la progresión y el desbloqueo.
///
/// Si un nivel está *desbloqueado* no se almacena aquí intencionalmente — eso es
/// por progreso del jugador, propiedad del repositorio de progreso, no de la
/// definición del nivel en sí (SRP y límites del agregado).
class Level {
  final LevelId id;

  /// Número de orden del nivel (base 1) para mostrar la progresión.
  final int number;

  /// Nivel de dificultad que afecta el multiplicador de puntos.
  final Difficulty difficulty;

  /// Referencia por identidad al tablero que el jugador debe resolver.
  /// El [Board] se carga/construye por separado (desde el JSON del backend)
  /// y se pasa a [GameSession] junto con este Level.
  final BoardId boardId;

  /// Configuración de puntuación y límites del nivel.
  final LevelConfig config;

  /// Si el nivel se juega sobre la superficie de un cubo (3D) en vez de un
  /// tablero plano. Lo decide el `dimension` del layout; la UI lo usa para
  /// elegir la vista (plana o cubo) sin inspeccionar el tablero.
  final bool is3d;

  Level({
    required this.id,
    required this.number,
    required this.difficulty,
    required this.boardId,
    required this.config,
    this.is3d = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Level && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Level(#$number, $id, $difficulty)';
}
