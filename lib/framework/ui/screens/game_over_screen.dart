import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../providers.dart';

/// Pantalla de derrota: reintentar o volver.
class GameOverScreen extends ConsumerWidget {
  final DefeatArgs args;

  const GameOverScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sentiment_dissatisfied,
                size: 96, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(strings.defeat, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(strings.defeatHint, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 40),
            FilledButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.game,
                arguments: GameArgs(args.levelId),
              ),
              icon: const Icon(Icons.replay),
              label: Text(strings.retry),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.popUntil(
                context,
                (route) => route.settings.name == AppRoutes.levels ||
                    route.isFirst,
              ),
              child: Text(strings.backToLevels),
            ),
          ],
        ),
      ),
    );
  }
}
