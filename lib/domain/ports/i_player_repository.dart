import '../value_objects/level_id.dart';

/// Puerto para el progreso del jugador: qué niveles ha completado y, por tanto,
/// cuáles están desbloqueados.
///
/// Es distinto de [IScoreRepository] por responsabilidad —
/// progreso/desbloqueo vs. puntos/leaderboard (principio SRP). Las
/// implementaciones pueden persistir localmente y/o sincronizar con el backend.
abstract interface class IPlayerRepository {
  /// Los ids de cada nivel que el jugador ha completado.
  Future<Set<LevelId>> completedLevels();

  /// Registra el nivel con [id] como completado.
  Future<void> markCompleted(LevelId id);
}
