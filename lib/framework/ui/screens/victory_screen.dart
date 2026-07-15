import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/value_objects/level_id.dart';
import '../../local/asset_level_seeder.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/decorative_backdrop.dart';

/// Pantalla de victoria: celebración con confeti, trofeo con rebote y
/// puntuación con conteo incremental.
class VictoryScreen extends ConsumerWidget {
  final VictoryArgs args;

  const VictoryScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    // El cubo es un modo aparte (niveles 21-23); el plano va 1-20.
    final hasNext = args.is3d
        ? args.levelNumber < AssetLevelSeeder.levelCount
        : args.levelNumber < AssetLevelSeeder.flatLevelCount;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecorativeBackdrop(glowColor: AppColors.primary),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  // Trofeo con scale-in elástico.
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 750),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: const Icon(Icons.emoji_events,
                        size: 104, color: AppColors.accent),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    strings.victory,
                    textAlign: TextAlign.center,
                    style: text.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Puntuación con conteo incremental (count-up).
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: args.score.points),
                    duration: const Duration(milliseconds: 950),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Text(
                      '$value',
                      textAlign: TextAlign.center,
                      style: text.displaySmall?.copyWith(
                        color: AppColors.accent,
                        fontSize: AppTextSizes.display + 8,
                      ),
                    ),
                  ),
                  Text(
                    '${strings.score} · ${strings.moves}: '
                    '${args.score.moves} · ${strings.time}: '
                    '${args.score.time.inSeconds}s',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                  const Spacer(flex: 2),
                  if (hasNext)
                    PrimaryButton(
                      icon: Icons.skip_next,
                      label: strings.nextLevel,
                      onPressed: () {
                        final next = args.levelNumber + 1;
                        final nextId = args.is3d
                            ? 'cube-${(next - AssetLevelSeeder.flatLevelCount).toString().padLeft(2, '0')}'
                            : 'level-${next.toString().padLeft(2, '0')}';
                        Navigator.pushReplacementNamed(
                          context,
                          args.is3d ? AppRoutes.cubeGame : AppRoutes.game,
                          arguments: GameArgs(LevelId(nextId)),
                        );
                      },
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    icon: Icons.map_outlined,
                    label: strings.backToLevels,
                    onPressed: () => Navigator.popUntil(
                      context,
                      (route) =>
                          route.settings.name ==
                              (args.is3d
                                  ? AppRoutes.cubeLevels
                                  : AppRoutes.levels) ||
                          route.isFirst,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TertiaryButton(
                    icon: Icons.leaderboard_outlined,
                    label: strings.leaderboardTitle,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.leaderboard,
                      arguments: args.levelId,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
          const Positioned.fill(child: ConfettiOverlay()),
        ],
      ),
    );
  }
}
