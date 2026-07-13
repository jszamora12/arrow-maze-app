import 'package:flutter/foundation.dart';

import '../../application/ports/i_session_provider.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../domain/value_objects/level_id.dart';
import '../../domain/value_objects/score.dart';

/// ViewModel del leaderboard de un nivel: mejores puntuaciones (remotas si
/// hay conexión, locales si no — la política vive en el repositorio).
class LeaderboardViewModel extends ChangeNotifier {
  final IScoreRepository _scores;
  final ISessionProvider _session;

  LeaderboardViewModel(this._scores, this._session);

  bool _isLoading = false;
  List<Score> _entries = const [];
  String? _currentUsername;

  bool get isLoading => _isLoading;
  List<Score> get entries => _entries;

  String? get currentUsername => _currentUsername;

  Future<void> load(LevelId levelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUsername = await _session.currentUsername;
      final rawEntries = await _scores.leaderboard(levelId, limit: 100);
      
      // Filtrar la mejor puntuación por usuario
      final bestScores = <String, Score>{};
      for (final score in rawEntries) {
        final key = score.username ?? '';
        if (key.isEmpty) continue; // Ignorar anónimos o manejarlos diferente
        if (!bestScores.containsKey(key) || score.points > bestScores[key]!.points) {
          bestScores[key] = score;
        }
      }
      
      _entries = bestScores.values.toList()..sort((a, b) => b.points.compareTo(a.points));
      if (_entries.length > 10) {
        _entries = _entries.sublist(0, 10);
      }
    } catch (_) {
      _entries = const [];
    }
    _isLoading = false;
    notifyListeners();
  }
}
