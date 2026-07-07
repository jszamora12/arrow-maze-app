import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adapters/repositories/data_sources.dart';
import 'framework/audio/audio_manager.dart';
import 'framework/di/injection_container.dart';
import 'framework/local/asset_level_seeder.dart';
import 'framework/routes/app_routes.dart';
import 'framework/ui/neon_palette.dart';
import 'framework/ui/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // Siembra los 15 niveles empaquetados para poder jugar sin backend.
  await AssetLevelSeeder(rootBundle, getIt<ILevelLocalDataSource>())
      .seedIfNeeded();
  runApp(const ProviderScope(child: ArrowMazeApp()));
}

class ArrowMazeApp extends ConsumerWidget {
  const ArrowMazeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    // Único punto reactivo del audio: al construirse por primera vez arranca
    // el tema (o no, según el ajuste guardado) y, gracias a select, este
    // build solo se repite cuando soundEnabled cambia — sin importar en qué
    // pantalla esté el jugador.
    final soundEnabled =
        ref.watch(settingsViewModelProvider.select((vm) => vm.soundEnabled));
    AudioManager.instance.enabled = soundEnabled;

    return MaterialApp(
      title: strings.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: NeonPalette.arrows.first,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: NeonPalette.background,
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.menu,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
