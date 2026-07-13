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
    final username = await _session.currentUsername;
    final scoreWithUsername = Score(
      points: score.points,
      moves: score.moves,
      time: score.time,
      username: username,
    );
    final data = ScoreMapper.toData(scoreWithUsername);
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
    final local = (await _local.readScores(levelId.value))
        .map(ScoreMapper.toDomain)
        .toList();

    List<Score> remote = [];
    try {
      final rawRemote =
          await _remote.fetchLevelLeaderboard(levelId.value, limit: limit);
      remote = rawRemote.map(ScoreMapper.toDomain).toList();
    } catch (_) {
      // Sin conexión: solo tendremos los locales.
    }

    final merged = [...local, ...remote]..sort();

    // Filtramos posibles duplicados exactos (si la puntuación local ya 
    // se había subido y descargado como remota).
    final unique = <Score>[];
    for (final s in merged) {
      if (!unique.any((u) =>
          u.points == s.points &&
          u.moves == s.moves &&
          u.time == s.time &&
          u.username == s.username)) {
        unique.add(s);
      }
    }

    return unique.take(limit).toList();
  }
}
