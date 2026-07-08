import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../adapters/viewmodels/game_view_model.dart';
import '../../i18n/app_strings.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/board_widget.dart';

/// Pantalla de juego: tablero neón interactivo y HUD de flechas/movimientos.
class GameScreen extends ConsumerStatefulWidget {
  final GameArgs args;

  const GameScreen({super.key, required this.args});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Carga tras el primer frame para que el provider ya esté montado.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameViewModelProvider).loadAndStart(widget.args.levelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(gameViewModelProvider);

    _maybeNavigate(vm);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          vm.session != null
              ? '${strings.level} ${vm.session!.level.number}'
              : strings.appTitle,
        ),
      ),
      body: switch (vm.phase) {
        GamePhase.loading => const Center(child: CircularProgressIndicator()),
        GamePhase.error => Center(child: Text(strings.loadError)),
        _ => Column(
            children: [
              _Hud(strings: strings, vm: vm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: BoardWidget(
                      tiles: vm.tiles,
                      arrows: vm.displayArrows,
                      blockedArrowId: vm.blockedArrowId,
                      flyingArrow: vm.flyingArrow,
                      flightProgress: vm.flightProgress,
                      onCellTap: vm.fireAt,
                      onCellLongPress: vm.rotateAt,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
                child: vm.phase == GamePhase.replaying
                    ? TertiaryButton(
                        icon: Icons.fast_forward,
                        label: strings.skipReplay,
                        onPressed: vm.skipReplay,
                      )
                    : Text(
                        strings.rotateHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
              ),
            ],
          ),
      },
    );
  }

  void _maybeNavigate(GameViewModel vm) {
    if (_navigated) return;
    final session = vm.session;
    if (session == null) return;

    if (vm.phase == GamePhase.victory && vm.finalScore != null) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.victory,
          arguments: VictoryArgs(
            session.level.id,
            session.level.number,
            vm.finalScore!,
          ),
        );
      });
    } else if (vm.phase == GamePhase.defeat) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.defeat,
          arguments: DefeatArgs(session.level.id),
        );
      });
    }
  }
}

class _Hud extends StatelessWidget {
  final AppStrings strings;
  final GameViewModel vm;

  const _Hud({required this.strings, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _HudChip(
            icon: Icons.touch_app_outlined,
            label: strings.movesLeft,
            value: '${vm.movesRemaining}',
          ),
          const SizedBox(width: AppSpacing.lg),
          // El contador central es el foco visual: flechas por despejar.
          _ArrowCounterPill(label: strings.arrowsLeft, value: vm.remainingArrows),
          const SizedBox(width: AppSpacing.lg),
          _HudChip(
            icon: Icons.schedule_outlined,
            label: strings.time,
            value: '${vm.elapsed.inSeconds}s',
          ),
        ],
      ),
    );
  }
}

/// Chip secundario del HUD: icono + valor arriba, etiqueta caption debajo.
class _HudChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HudChip({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppTextSizes.body, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                value,
                style: text.titleMedium?.copyWith(height: 1.0),
              ),
            ],
          ),
          Text(label, style: text.bodySmall?.copyWith(height: 1.2)),
        ],
      ),
    );
  }
}

/// El contador protagonista: flechas restantes en display grande con glow.
class _ArrowCounterPill extends StatelessWidget {
  final String label;
  final int value;

  const _ArrowCounterPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: text.headlineMedium?.copyWith(height: 1.05),
          ),
          Text(label, style: text.bodySmall?.copyWith(height: 1.1)),
        ],
      ),
    );
  }
}
