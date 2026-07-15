import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/value_objects/level_id.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/decorative_backdrop.dart';

/// Pantalla de inicio: título y accesos a jugar y ajustes.
class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = ref.read(settingsViewModelProvider);
      if (!settings.hasSeenTutorial) {
        settings.markTutorialAsSeen();
        Navigator.pushNamed(context, AppRoutes.tutorial);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecorativeBackdrop(glowColor: AppColors.primary),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.alt_route,
                    size: 96, color: AppColors.primary),
                const SizedBox(height: AppSpacing.lg),
                Text(strings.appTitle,
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: AppSpacing.xxl + AppSpacing.lg),
                PrimaryButton(
                  icon: Icons.play_arrow,
                  label: strings.play,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.levels),
                ),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  icon: Icons.settings_outlined,
                  label: strings.settings,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.settings),
                ),
                const SizedBox(height: AppSpacing.md),
                TertiaryButton(
                  icon: Icons.help_outline,
                  label: strings.howToPlay,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.tutorial),
                ),
                // Accesos temporales al desarrollo del cubo 3D. Solo en debug.
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    icon: Icons.view_in_ar,
                    label: '3D level (debug)',
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.cubeGame,
                      arguments: const GameArgs(LevelId('cube-01')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
