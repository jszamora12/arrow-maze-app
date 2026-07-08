import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adapters/repositories/data_sources.dart';
import 'framework/audio/audio_manager.dart';
import 'framework/di/injection_container.dart';
import 'framework/haptics/haptics_manager.dart';
import 'framework/local/asset_level_seeder.dart';
import 'framework/routes/app_routes.dart';
import 'framework/ui/providers.dart';
import 'framework/ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // Siembra los 15 niveles empaquetados para poder jugar sin backend.
  await AssetLevelSeeder(rootBundle, getIt<ILevelLocalDataSource>())
      .seedIfNeeded();
  // Precarga los pools de SFX para que el primer disparo no pague latencia.
  unawaited(AudioManager.instance.preload());
  runApp(const ProviderScope(child: ArrowMazeApp()));
}

class ArrowMazeApp extends ConsumerWidget {
  const ArrowMazeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    // Único punto reactivo del audio: al construirse por primera vez arranca
    // el tema (o no, según los ajustes guardados) y, gracias a select, este
    // build solo se repite cuando algún canal cambia — sin importar en qué
    // pantalla esté el jugador.
    final sfxEnabled =
        ref.watch(settingsViewModelProvider.select((vm) => vm.sfxEnabled));
    AudioManager.instance.sfxEnabled = sfxEnabled;
    final musicEnabled =
        ref.watch(settingsViewModelProvider.select((vm) => vm.musicEnabled));
    AudioManager.instance.musicEnabled = musicEnabled;
    final vibrationEnabled = ref.watch(
        settingsViewModelProvider.select((vm) => vm.vibrationEnabled));
    HapticsManager.instance.enabled = vibrationEnabled;

    return MaterialApp(
      title: strings.appTitle,
      theme: AppTheme.dark(),
      initialRoute: AppRoutes.menu,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
