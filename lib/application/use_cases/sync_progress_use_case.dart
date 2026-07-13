import '../../adapters/models/score_data.dart';
import '../../domain/ports/i_player_repository.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../adapters/repositories/data_sources.dart';
import '../../framework/remote/player_remote_gateway.dart';
import 'base_use_case.dart';

class SyncProgressUseCase extends BaseUseCase<NoParams, void> {
  final IPlayerRepository _playerRepo;
  final IScoreRepository _scoreRepo;
  final IProgressLocalDataSource _playerDao;
  final IScoreLocalDataSource _scoreDao;
  final PlayerRemoteGateway _remote;

  SyncProgressUseCase(
    this._playerRepo,
    this._scoreRepo,
    this._playerDao,
    this._scoreDao,
    this._remote,
  );

  @override
  Future<void> run(NoParams input) async {
    final completedLevels = await _playerRepo.completedLevels();
    final List<Map<String, dynamic>> completions = [];

    // Recopilar el mejor intento local por cada nivel completado.
    for (final levelId in completedLevels) {
      final bestScore = await _scoreRepo.best(levelId);
      if (bestScore != null) {
        completions.add({
          'levelId': levelId.value,
          'points': bestScore.points,
          'moves': bestScore.moves,
          'time': bestScore.time.inSeconds,
          'completedAt': DateTime.now().toUtc().toIso8601String(),
        });
        
        // Al iniciar sesión, subimos cada puntuación local a la tabla 
        // de clasificación pública para que aparezca en el leaderboard.
        await _scoreRepo.save(levelId, bestScore);
      }
    }

    try {
      // Si la sincronización ocurre, el backend unificará progreso remoto y local.
      final merged = await _remote.syncProgress(completions);
      
      // Sobrescribir almacenamiento local offline con el resultado combinado (best-wins).
      for (final remoteRecord in merged) {
        final levelIdStr = remoteRecord['levelId'] as String;
        await _playerDao.addCompletedLevelId(levelIdStr);
        await _scoreDao.saveScore(
          levelIdStr,
          ScoreData(
            points: remoteRecord['points'] as int,
            moves: remoteRecord['moves'] as int,
            timeSeconds: (remoteRecord['time'] as num).toInt(),
          ),
        );
      }
    } catch (_) {
      // Ignorar fallback si falla por no tener conexión, se re-intentará 
      // en el próximo inicio de sesión.
    }
  }
}
