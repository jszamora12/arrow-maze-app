import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../providers.dart';

/// Pantalla de selección: cuadrícula de niveles con su estado de desbloqueo.
class LevelSelectScreen extends ConsumerWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(levelSelectViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.selectLevel)),
      body: Builder(builder: (context) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null) {
          return Center(child: Text(strings.loadError));
        }
        return GridView.count(
          crossAxisCount: 3,
          padding: const EdgeInsets.all(16),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (final entry in vm.levels)
              _LevelTile(
                number: entry.level.number,
                unlocked: entry.unlocked,
                label: strings.level,
                onTap: entry.unlocked
                    ? () async {
                        await Navigator.pushNamed(
                          context,
                          AppRoutes.game,
                          arguments: GameArgs(entry.level.id),
                        );
                        // Al volver, refresca los desbloqueos.
                        ref.invalidate(levelSelectViewModelProvider);
                      }
                    : null,
              ),
          ],
        );
      }),
    );
  }
}

class _LevelTile extends StatelessWidget {
  final int number;
  final bool unlocked;
  final String label;
  final VoidCallback? onTap;

  const _LevelTile({
    required this.number,
    required this.unlocked,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: unlocked ? scheme.primaryContainer : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            unlocked
                ? Text('$number', style: Theme.of(context).textTheme.headlineMedium)
                : Icon(Icons.lock, color: scheme.outline),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
