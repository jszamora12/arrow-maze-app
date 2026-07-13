import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/value_objects/level_id.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/decorative_backdrop.dart';

/// Leaderboard de un nivel: mejores puntuaciones (remotas u offline).
class LeaderboardScreen extends ConsumerStatefulWidget {
  final LevelId levelId;

  const LeaderboardScreen({super.key, required this.levelId});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(leaderboardViewModelProvider).load(widget.levelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(leaderboardViewModelProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.leaderboardTitle)),
      body: Builder(builder: (context) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.entries.isEmpty) {
          // Estado vacío con ritmo: backdrop decorativo + mensaje centrado.
          return Stack(
            children: [
              const Positioned.fill(
                child: DecorativeBackdrop(glowColor: AppColors.accent),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.emoji_events_outlined,
                        size: 72, color: AppColors.textSecondary),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      strings.leaderboardEmpty,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: vm.entries.length,
          separatorBuilder: (_, _) =>
              const Divider(color: AppColors.outline, height: 1),
          itemBuilder: (context, index) {
            final score = vm.entries[index];
            final isTop = index == 0;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    isTop ? AppColors.accent : AppColors.surfaceRaised,
                foregroundColor:
                    isTop ? AppColors.background : AppColors.textPrimary,
                child: Text('${index + 1}'),
              ),
              title: Text(
                score.username != null && score.username!.isNotEmpty
                    ? '${score.username}: ${score.points} pts'
                    : '${score.points} pts',
                style: text.titleMedium?.copyWith(
                  color: isTop ? AppColors.accent : AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                '${strings.moves}: ${score.moves} · '
                '${strings.time}: ${score.time.inSeconds}s',
                style: text.bodySmall,
              ),
            );
          },
        );
      }),
    );
  }
}
