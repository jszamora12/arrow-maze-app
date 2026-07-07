import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../providers.dart';

/// Pantalla de inicio: título y accesos a jugar y ajustes.
class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.alt_route, size: 96, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(strings.appTitle, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 48),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.levels),
              icon: const Icon(Icons.play_arrow),
              label: Text(strings.play),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
              icon: const Icon(Icons.settings),
              label: Text(strings.settings),
            ),
          ],
        ),
      ),
    );
  }
}
