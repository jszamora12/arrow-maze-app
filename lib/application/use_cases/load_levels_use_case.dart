import '../../domain/entities/level.dart';
import '../../domain/ports/i_level_repository.dart';
import '../../domain/ports/i_player_repository.dart';
import 'base_use_case.dart';

/// Un nivel del catálogo junto con si está desbloqueado, para la pantalla de
/// selección de niveles.
class UnlockableLevel {
  final Level level;
  final bool unlocked;
  const UnlockableLevel(this.level, this.unlocked);
}

/// Caso de uso: lista todos los niveles con su estado de desbloqueo.
///
/// Combina dos fuentes ([ILevelRepository] para el catálogo e [IPlayerRepository]
/// para el progreso) y aplica la política de progresión: el primer nivel siempre
/// está desbloqueado; cada nivel posterior se desbloquea al completar el anterior.
class LoadLevelsUseCase extends BaseUseCase<NoParams, List<UnlockableLevel>> {
  final ILevelRepository _levels;
  final IPlayerRepository _players;

  LoadLevelsUseCase(this._levels, this._players);

  @override
  Future<List<UnlockableLevel>> run(NoParams input) async {
    final levels = await _levels.getAll();
    final completed = await _players.completedLevels();

    final ordered = [...levels]..sort((a, b) => a.number.compareTo(b.number));
    final result = <UnlockableLevel>[];
    for (var i = 0; i < ordered.length; i++) {
      final unlocked = i == 0 || completed.contains(ordered[i - 1].id);
      result.add(UnlockableLevel(ordered[i], unlocked));
    }
    return result;
  }
}
