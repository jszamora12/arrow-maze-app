import 'package:flutter/foundation.dart';

import '../../domain/ports/i_score_repository.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';

/// ViewModel del leaderboard de un nivel: mejores puntuaciones (remotas si
/// hay conexión, locales si no — la política vive en el repositorio).
class LeaderboardViewModel extends ChangeNotifier {
  final IScoreRepository _scores;

  LeaderboardViewModel(this._scores);

  bool _isLoading = false;
  List<Score> _entries = const [];

  bool get isLoading => _isLoading;
  List<Score> get entries => _entries;

  Future<void> load(LevelId levelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _entries = await _scores.leaderboard(levelId);
    } catch (_) {
      _entries = const [];
    }
    _isLoading = false;
    notifyListeners();
  }
}
