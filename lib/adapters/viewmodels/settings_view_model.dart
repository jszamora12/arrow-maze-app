import 'package:flutter/foundation.dart';

import '../../adapters/repositories/data_sources.dart';
import '../../application/ports/i_session_provider.dart';
import '../../application/use_cases/base_use_case.dart';
import '../../application/use_cases/use_case.dart';
import '../../domain/ports/i_player_repository.dart';
import '../../framework/local/settings_dao.dart';
import '../../framework/remote/auth_remote_gateway.dart';

/// ViewModel MVVM de ajustes: idioma, sonido y sesión de usuario.
class SettingsViewModel extends ChangeNotifier {
  final SettingsDao _settings;
  final AuthRemoteGateway _auth;
  final ISessionProvider _sessionReader;
  final ISessionStorage _sessionWriter;
  final UseCase<NoParams, void> _syncProgress;
  final IPlayerRepository _playerRepo;

  SettingsViewModel({
    required SettingsDao settings,
    required AuthRemoteGateway auth,
    required ISessionProvider sessionReader,
    required ISessionStorage sessionWriter,
    required UseCase<NoParams, void> syncProgress,
    required IPlayerRepository playerRepo,
  })  : _settings = settings,
        _auth = auth,
        _sessionReader = sessionReader,
        _sessionWriter = sessionWriter,
        _syncProgress = syncProgress,
        _playerRepo = playerRepo {
    _locale = _settings.locale;
    _sfxEnabled = _settings.sfxEnabled;
    _musicEnabled = _settings.musicEnabled;
    _vibrationEnabled = _settings.vibrationEnabled;
    _hasSeenTutorial = _settings.hasSeenTutorial;
    _refreshSession();
  }

  late String _locale;
  late bool _sfxEnabled;
  late bool _musicEnabled;
  late bool _vibrationEnabled;
  late bool _hasSeenTutorial;
  bool _isAuthenticated = false;
  bool _isBusy = false;
  bool _authFailed = false;

  String get locale => _locale;
  bool get sfxEnabled => _sfxEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  bool get hasSeenTutorial => _hasSeenTutorial;
  bool get isAuthenticated => _isAuthenticated;
  bool get isBusy => _isBusy;
  bool get authFailed => _authFailed;

  Future<bool> hasLocalProgress() async {
    final levels = await _playerRepo.completedLevels();
    return levels.isNotEmpty;
  }

  Future<void> setLocale(String code) async {
    _locale = code;
    await _settings.saveLocale(code);
    notifyListeners();
  }

  Future<void> setSfxEnabled(bool enabled) async {
    _sfxEnabled = enabled;
    await _settings.saveSfxEnabled(enabled);
    notifyListeners();
  }

  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    await _settings.saveMusicEnabled(enabled);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    _vibrationEnabled = enabled;
    await _settings.saveVibrationEnabled(enabled);
    notifyListeners();
  }

  Future<void> markTutorialAsSeen() async {
    _hasSeenTutorial = true;
    await _settings.saveHasSeenTutorial(true);
    notifyListeners();
  }

  Future<void> login(String email, String password) => _authenticate(
        () => _auth.login(email: email, password: password),
      );

  Future<void> register(String email, String username, String password) =>
      _authenticate(
        () => _auth.register(
          // Id estable por instalación: soporte offline-first sin backend de ids.
          userId: 'u-${DateTime.now().millisecondsSinceEpoch}',
          email: email,
          username: username,
          password: password,
        ),
      );

  Future<void> logout() async {
    await _sessionWriter.clearToken();
    await _refreshSession();
  }

  Future<void> _authenticate(Future<String> Function() request) async {
    _isBusy = true;
    _authFailed = false;
    notifyListeners();
    try {
      final token = await request();
      await _sessionWriter.saveToken(token);
      // Sincronizar el progreso local guardado en Hive con el backend 
      // tan pronto como hayamos iniciado sesión con éxito.
      await _syncProgress.execute(const NoParams());
    } catch (_) {
      _authFailed = true;
    }
    _isBusy = false;
    await _refreshSession();
  }

  Future<void> _refreshSession() async {
    _isAuthenticated = await _sessionReader.isAuthenticated();
    notifyListeners();
  }
}
