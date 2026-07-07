import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/value_objects/level_id.dart';
import '../../local/asset_level_seeder.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';

/// Pantalla de victoria: puntuación y navegación al siguiente nivel.
class VictoryScreen extends ConsumerWidget {
  final VictoryArgs args;

  const VictoryScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final hasNext = args.levelNumber < AssetLevelSeeder.levelCount;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 96, color: Colors.amber),
            const SizedBox(height: 16),
            Text(strings.victory, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 24),
            Text(
              '${strings.score}: ${args.score.points}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text('${strings.moves}: ${args.score.moves} · '
                '${strings.time}: ${args.score.time.inSeconds}s'),
            const SizedBox(height: 40),
            if (hasNext)
              FilledButton.icon(
                onPressed: () {
                  final next = args.levelNumber + 1;
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.game,
                    arguments: GameArgs(
                      LevelId('level-${next.toString().padLeft(2, '0')}'),
                    ),
                  );
                },
                icon: const Icon(Icons.skip_next),
                label: Text(strings.nextLevel),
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
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.leaderboard,
                arguments: args.levelId,
              ),
              child: const Text('Leaderboard'),
            ),
          ],
        ),
      ),
    );
  }
}
