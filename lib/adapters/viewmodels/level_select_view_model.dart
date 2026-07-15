import 'package:flutter/foundation.dart';

import '../../application/use_cases/base_use_case.dart';
import '../../application/use_cases/load_levels_use_case.dart';
import '../../application/use_cases/use_case.dart';
import '../../domain/entities/level.dart';
import '../../domain/ports/i_player_repository.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../domain/value_objects/score.dart';

/// Un nodo del mapa de progresión: nivel + estado + récord personal.
class JourneyNode {
  final Level level;
  final bool unlocked;
  final bool completed;
  final Score? best;

  const JourneyNode({
    required this.level,
    required this.unlocked,
    required this.completed,
    this.best,
  });

  /// El nodo "actual": el primero desbloqueado sin completar.
  bool get isCurrent => unlocked && !completed;
}

/// ViewModel MVVM del mapa de niveles (journey map): catálogo con estado de
/// desbloqueo, completado y mejor marca por nivel.
///
/// El desbloqueo viene del caso de uso LoadLevels; el completado y el récord
/// son datos de presentación que se leen directamente de los puertos de
/// dominio (consultas de solo lectura, sin lógica de juego).
class LevelSelectViewModel extends ChangeNotifier {
  final UseCase<NoParams, List<UnlockableLevel>> _loadLevels;
  final IPlayerRepository _players;
  final IScoreRepository _scores;

  LevelSelectViewModel(this._loadLevels, this._players, this._scores);

  bool _isLoading = false;
  String? _error;
  List<JourneyNode> _nodes = const [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<JourneyNode> get nodes => _nodes;

  /// Índice del nodo actual (para el auto-scroll del mapa), o el último.
  int get currentIndex {
    final index = _nodes.indexWhere((n) => n.isCurrent);
    return index >= 0 ? index : _nodes.length - 1;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final unlockables = await _loadLevels.execute(const NoParams());
      final completed = await _players.completedLevels();

      _nodes = [
        // Los niveles 3D (cubo) son un modo aparte, no van en el mapa de
        // progresión plano.
        for (final entry in unlockables.where((e) => !e.level.is3d))
          JourneyNode(
            level: entry.level,
            unlocked: entry.unlocked,
            completed: completed.contains(entry.level.id),
            best: completed.contains(entry.level.id)
                ? await _scores.best(entry.level.id)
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
