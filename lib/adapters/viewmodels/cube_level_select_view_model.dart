import 'package:flutter/foundation.dart';

import '../../application/use_cases/base_use_case.dart';
import '../../application/use_cases/load_levels_use_case.dart';
import '../../application/use_cases/use_case.dart';
import '../../domain/entities/level.dart';
import '../../domain/ports/i_player_repository.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../domain/value_objects/score.dart';

/// Una opción del modo Cubo 3D: el nivel, si está completado y su mejor marca.
class CubeLevelChoice {
  final Level level;
  final bool completed;
  final Score? best;

  const CubeLevelChoice({
    required this.level,
    required this.completed,
    this.best,
  });
}

/// ViewModel del modo Cubo 3D: lista los niveles de cubo, **todos accesibles**
/// (es un modo distinto de la progresión plana, no tiene desbloqueo secuencial).
class CubeLevelSelectViewModel extends ChangeNotifier {
  final UseCase<NoParams, List<UnlockableLevel>> _loadLevels;
  final IPlayerRepository _players;
  final IScoreRepository _scores;

  CubeLevelSelectViewModel(this._loadLevels, this._players, this._scores);

  bool _isLoading = false;
  String? _error;
  List<CubeLevelChoice> _levels = const [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<CubeLevelChoice> get levels => _levels;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final all = await _loadLevels.execute(const NoParams());
      final completed = await _players.completedLevels();

      final cubes = all
          .where((entry) => entry.level.is3d)
          .map((entry) => entry.level)
          .toList()
        ..sort((a, b) => a.number.compareTo(b.number));

      _levels = [
        for (final level in cubes)
          CubeLevelChoice(
            level: level,
            completed: completed.contains(level.id),
            best: completed.contains(level.id)
                ? await _scores.best(level.id)
                : null,
          ),
      ];
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
