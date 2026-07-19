import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/decorative_backdrop.dart';

/// Pantalla de inicio: título y accesos a jugar y ajustes.
///
/// El tutorial NO se abre solo al entrar: es accesible bajo demanda con el
/// botón "Cómo jugar", para que la primera pantalla sea directa al juego.
class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  icon: Icons.view_in_ar,
                  label: strings.cubeMode,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.cubeLevels),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
