import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/decorative_backdrop.dart';

/// Pantalla de derrota: te quedaste sin movimientos.
class GameOverScreen extends ConsumerWidget {
  final DefeatArgs args;

  const GameOverScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecorativeBackdrop(glowColor: AppColors.danger),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.easeOutBack,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: const Icon(Icons.hourglass_disabled,
                        size: 96, color: AppColors.danger),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    strings.defeat,
                    textAlign: TextAlign.center,
                    style: text.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    strings.defeatHint,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const Spacer(flex: 2),
                  PrimaryButton(
                    icon: Icons.replay,
                    label: strings.retry,
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      args.is3d ? AppRoutes.cubeGame : AppRoutes.game,
                      arguments: GameArgs(args.levelId),
                    ),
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
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
