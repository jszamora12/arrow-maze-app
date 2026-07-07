import '../../application/ports/i_session_provider.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';
import '../mappers/score_mapper.dart';
import 'data_sources.dart';

/// Implementación offline-first de [IScoreRepository]: toda puntuación se
/// guarda localmente; si hay sesión activa además se publica al backend, y un
/// fallo de red no rompe la partida (el juego funciona 100% offline).
class ScoreRepositoryImpl implements IScoreRepository {
  final IScoreLocalDataSource _local;
  final IScoreRemoteDataSource _remote;
  final ISessionProvider _session;

  ScoreRepositoryImpl(this._local, this._remote, this._session);

  @override
  Future<void> save(LevelId levelId, Score score) async {
    final data = ScoreMapper.toData(score);
    await _local.saveScore(levelId.value, data);

    if (await _session.isAuthenticated()) {
      try {
        await _remote.submitScore(
          recordId: '${levelId.value}-${DateTime.now().microsecondsSinceEpoch}',
          levelId: levelId.value,
          score: data,
        );
      } catch (_) {
        // Sin conexión: la marca local ya está guardada; el backend la
        // recibirá en el próximo sync de progreso.
      }
    }
  }

  @override
  Future<Score?> best(LevelId levelId) async {
    final scores = await _local.readScores(levelId.value);
    if (scores.isEmpty) return null;
    final sorted = scores.map(ScoreMapper.toDomain).toList()..sort();
    return sorted.first;
  }

  @override
  Future<List<Score>> leaderboard(LevelId levelId, {int limit = 10}) async {
    try {
      final remote =
          await _remote.fetchLevelLeaderboard(levelId.value, limit: limit);
      if (remote.isNotEmpty) {
        return remote.map(ScoreMapper.toDomain).toList();
      }
    } catch (_) {
      // Sin conexión: cae al historial local.
    }
    final local = (await _local.readScores(levelId.value))
        .map(ScoreMapper.toDomain)
        .toList()
      ..sort();
    return local.take(limit).toList();
  }
}
