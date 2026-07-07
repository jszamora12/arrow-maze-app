import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/value_objects/level_id.dart';
import '../providers.dart';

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

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.entries.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final score = vm.entries[index];
                return ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text('${score.points} pts'),
                  subtitle: Text(
                    '${strings.moves}: ${score.moves} · '
                    '${strings.time}: ${score.time.inSeconds}s',
                  ),
                );
              },
            ),
    );
  }
}
