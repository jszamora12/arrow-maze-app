import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../adapters/viewmodels/cube_game_view_model.dart';
import '../../i18n/app_strings.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/cube/cube_game_view.dart';

/// Pantalla de juego 3D: el nivel sobre la superficie de un cubo rotable.
/// Tocar una flecha la dispara (física de superficie), arrastrar rota y los
/// botones de lupa hacen zoom. Carga y puntúa por el mismo flujo que el 2D.
class CubeGameScreen extends ConsumerStatefulWidget {
  final GameArgs args;

  const CubeGameScreen({super.key, required this.args});

  @override
  ConsumerState<CubeGameScreen> createState() => _CubeGameScreenState();
}

class _CubeGameScreenState extends ConsumerState<CubeGameScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cubeGameViewModelProvider).loadAndStart(widget.args.levelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(cubeGameViewModelProvider);

    _maybeNavigate(vm);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          vm.session != null
              ? '${strings.level} ${vm.session!.level.number}'
              : strings.appTitle,
        ),
        actions: [
          IconButton(
            tooltip: 'Reset',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: vm.resetView,
          ),
        ],
      ),
      body: switch (vm.phase) {
        CubeGamePhase.loading =>
          const Center(child: CircularProgressIndicator()),
        CubeGamePhase.error => Center(child: Text(strings.loadError)),
        _ => Stack(
            children: [
              Positioned.fill(
                child: CubeGameView(
                  board: vm.board!,
                  rotX: vm.rotX,
                  rotY: vm.rotY,
                  zoom: vm.zoom,
                  blockedArrowId: vm.blockedArrowId,
                  flyingArrow: vm.flyingArrow,
                  flightProgress: vm.flightProgress,
                  onTapCell: vm.fireAt,
                  onPanRotate: (delta) => vm.rotateBy(delta.dx, delta.dy),
                ),
              ),
              Positioned(
                top: AppSpacing.md,
                left: 0,
                right: 0,
                child: _Hud(
                  strings: strings,
                  remainingArrows: vm.remainingArrows,
                  movesRemaining: vm.movesRemaining,
                ),
              ),
              Positioned(
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: Column(
                  children: [
                    _ZoomButton(icon: Icons.zoom_in, onPressed: vm.zoomIn),
                    const SizedBox(height: AppSpacing.sm),
                    _ZoomButton(icon: Icons.zoom_out, onPressed: vm.zoomOut),
                  ],
                ),
              ),
            ],
          ),
      },
    );
  }

  void _maybeNavigate(CubeGameViewModel vm) {
    if (_navigated) return;
    final session = vm.session;
    if (session == null) return;

    if (vm.phase == CubeGamePhase.victory && vm.finalScore != null) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.victory,
          arguments: VictoryArgs(
            session.level.id,
            session.level.number,
            vm.finalScore!,
            is3d: true,
          ),
        );
      });
    } else if (vm.phase == CubeGamePhase.defeat) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.defeat,
          arguments: DefeatArgs(session.level.id, is3d: true),
        );
      });
    }
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _ZoomButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceRaised,
        foregroundColor: AppColors.textPrimary,
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

class _Hud extends StatelessWidget {
  final AppStrings strings;
  final int remainingArrows;
  final int movesRemaining;

  const _Hud({
    required this.strings,
    required this.remainingArrows,
    required this.movesRemaining,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Chip(
          icon: Icons.explore_outlined,
          value: '$remainingArrows ${strings.arrowsLeft}',
        ),
        const SizedBox(width: AppSpacing.md),
        _Chip(
          icon: Icons.touch_app_outlined,
          value: '$movesRemaining ${strings.movesLeft}',
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String value;

  const _Chip({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppTextSizes.body, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Text(value, style: const TextStyle(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
