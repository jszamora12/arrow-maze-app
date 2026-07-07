import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../adapters/viewmodels/game_view_model.dart';
import '../../i18n/app_strings.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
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
                      arrows: vm.arrows,
                      blockedArrowId: vm.blockedArrowId,
                      onCellTap: vm.fireAt,
                      onCellLongPress: vm.rotateAt,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Text(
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _stat(context, strings.movesLeft, '${vm.movesRemaining}'),
          // El contador central: flechas que quedan por despejar.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${vm.remainingArrows}',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          _stat(context, strings.time, '${vm.elapsed.inSeconds}s'),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) => Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      );
}
