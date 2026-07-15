import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../adapters/viewmodels/cube_game_view_model.dart';
import '../../adapters/viewmodels/cube_level_select_view_model.dart';
import '../../adapters/viewmodels/game_view_model.dart';
import '../../adapters/viewmodels/leaderboard_view_model.dart';
import '../../adapters/viewmodels/level_select_view_model.dart';
import '../../adapters/viewmodels/settings_view_model.dart';
import '../audio/audio_manager.dart';
import '../di/injection_container.dart';
import '../haptics/haptics_manager.dart';
import '../i18n/app_strings.dart';

/// Puente entre get_it (composition root) y Riverpod (ciclo de vida de los
/// ViewModels ligado a las pantallas). Los ViewModels se crean aquí con sus
/// dependencias ya resueltas; las pantallas solo observan.
final settingsViewModelProvider = ChangeNotifierProvider<SettingsViewModel>(
  (ref) => SettingsViewModel(
    settings: getIt(),
    auth: getIt(),
    sessionReader: getIt(),
    sessionWriter: getIt(),
    syncProgress: getIt(),
    playerRepo: getIt(),
  ),
);

/// Textos activos según el idioma elegido en ajustes.
final stringsProvider = Provider<AppStrings>(
  (ref) => AppStrings.byCode(ref.watch(settingsViewModelProvider).locale),
);

final levelSelectViewModelProvider =
    ChangeNotifierProvider.autoDispose<LevelSelectViewModel>(
  (ref) => LevelSelectViewModel(getIt(), getIt(), getIt())..load(),
);

final gameViewModelProvider =
    ChangeNotifierProvider.autoDispose<GameViewModel>((ref) {
  // El estado enabled ya se sincroniza reactivamente en ArrowMazeApp
  // (main.dart); aquí solo se conectan los efectos puntuales de la partida.
  return GameViewModel(
    getIt(),
    playSound: (name) => AudioManager.instance.play(
      GameSound.values.firstWhere((s) => s.name == name),
    ),
    playHaptic: HapticsManager.instance.play,
  );
});

final cubeLevelSelectViewModelProvider =
    ChangeNotifierProvider.autoDispose<CubeLevelSelectViewModel>(
  (ref) => CubeLevelSelectViewModel(getIt(), getIt(), getIt()),
);

final cubeGameViewModelProvider =
    ChangeNotifierProvider.autoDispose<CubeGameViewModel>((ref) {
  return CubeGameViewModel(
    getIt(),
    playSound: (name) => AudioManager.instance.play(
      GameSound.values.firstWhere((s) => s.name == name),
    ),
    playHaptic: HapticsManager.instance.play,
  );
});

final leaderboardViewModelProvider =
    ChangeNotifierProvider.autoDispose<LeaderboardViewModel>(
  (ref) => LeaderboardViewModel(getIt(), getIt()),
);
