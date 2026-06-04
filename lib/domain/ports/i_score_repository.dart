import '../value_objects/level_id.dart';
import '../value_objects/score.dart';

/// Puerto para almacenar y consultar puntuaciones, incluido el leaderboard
/// por nivel. Los casos de uso dependen de esta abstracción; los adaptadores
/// locales y remotos (backend) la implementan.
abstract interface class IScoreRepository {
  /// Persiste una [score] obtenida en [levelId].
  Future<void> save(LevelId levelId, Score score);

  /// La mejor puntuación registrada para [levelId], o `null` si no hay ninguna.
  Future<Score?> best(LevelId levelId);

  /// Las mejores puntuaciones para [levelId], ordenadas de mayor a menor.
  Future<List<Score>> leaderboard(LevelId levelId, {int limit = 10});
}
