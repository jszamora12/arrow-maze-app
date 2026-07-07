import 'package:flutter/foundation.dart';

import '../../application/use_cases/base_use_case.dart';
import '../../application/use_cases/load_levels_use_case.dart';
import '../../application/use_cases/use_case.dart';

/// ViewModel MVVM de la pantalla de selección de niveles: catálogo con el
/// estado de desbloqueo, cargado a través del caso de uso LoadLevels.
class LevelSelectViewModel extends ChangeNotifier {
  final UseCase<NoParams, List<UnlockableLevel>> _loadLevels;

  LevelSelectViewModel(this._loadLevels);

  bool _isLoading = false;
  String? _error;
  List<UnlockableLevel> _levels = const [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<UnlockableLevel> get levels => _levels;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _levels = await _loadLevels.execute(const NoParams());
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
