import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adapters/repositories/data_sources.dart';
import 'framework/di/injection_container.dart';
import 'framework/local/asset_level_seeder.dart';
import 'framework/routes/app_routes.dart';
import 'framework/ui/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // Siembra los 15 niveles empaquetados para poder jugar sin backend.
  await AssetLevelSeeder(rootBundle, getIt<ILevelLocalDataSource>())
      .seedIfEmpty();
  runApp(const ProviderScope(child: ArrowMazeApp()));
}

class ArrowMazeApp extends ConsumerWidget {
  const ArrowMazeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    return MaterialApp(
      title: strings.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.menu,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
