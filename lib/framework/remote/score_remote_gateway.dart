import '../../adapters/models/score_data.dart';
import '../../adapters/repositories/data_sources.dart';
import 'api_client.dart';

/// Gateway Dio de puntuaciones (POST /scores y GET /scores/leaderboard/level).
class ScoreRemoteGateway implements IScoreRemoteDataSource {
  final ApiClient _api;

  ScoreRemoteGateway(this._api);

  @override
  Future<void> submitScore({
    required String recordId,
    required String levelId,
    required ScoreData score,
  }) async {
    await _api.post('/scores', body: {
      'recordId': recordId,
      'levelId': levelId,
      'points': score.points,
      'moves': score.moves,
      'time': score.timeSeconds,
    });
  }

  @override
  Future<List<ScoreData>> fetchLevelLeaderboard(
    String levelId, {
    int limit = 10,
  }) async {
    final data = await _api.get(
      '/scores/leaderboard/level',
      query: {'levelId': levelId, 'limit': limit},
    ) as List;
    // El leaderboard remoto incluye puntos, movimientos, tiempo y nombre de usuario.
    return data
        .map((e) => Map<String, dynamic>.from(e as Map))
        .map((e) => ScoreData(
              points: e['points'] as int,
              moves: e['moves'] as int? ?? 0,
              timeSeconds: (e['time'] as num?)?.toInt() ?? 0,
              username: e['username'] as String?,
            ))
        .toList();
  }
}
