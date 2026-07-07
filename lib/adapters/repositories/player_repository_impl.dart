import '../../domain/ports/i_player_repository.dart';
import '../../domain/value_objects/level_id.dart';
import 'data_sources.dart';

/// Implementación local de [IPlayerRepository]: el progreso vive en el
/// dispositivo (Hive). La sincronización cross-device es del backend
/// (POST /players/sync) y se orquesta aparte; este repo no depende de la red.
class PlayerRepositoryImpl implements IPlayerRepository {
  final IProgressLocalDataSource _local;

  PlayerRepositoryImpl(this._local);

  @override
  Future<Set<LevelId>> completedLevels() async {
    final ids = await _local.readCompletedLevelIds();
    return ids.map(LevelId.new).toSet();
  }

  @override
  Future<void> markCompleted(LevelId id) => _local.addCompletedLevelId(id.value);
}
