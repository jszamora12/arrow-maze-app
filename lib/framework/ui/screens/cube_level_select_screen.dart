import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../adapters/viewmodels/cube_level_select_view_model.dart';
import '../../i18n/app_strings.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/decorative_backdrop.dart';

/// Modo Cubo 3D: los niveles sobre superficie de cubo, como un modo aparte de la
/// progresión plana. Todos accesibles; tocar uno abre la pantalla de juego 3D.
class CubeLevelSelectScreen extends ConsumerStatefulWidget {
  const CubeLevelSelectScreen({super.key});

  @override
  ConsumerState<CubeLevelSelectScreen> createState() =>
      _CubeLevelSelectScreenState();
}

class _CubeLevelSelectScreenState
    extends ConsumerState<CubeLevelSelectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cubeLevelSelectViewModelProvider).load();
    });
  }

  Future<void> _play(CubeLevelChoice choice) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.cubeGame,
      arguments: GameArgs(choice.level.id),
    );
    if (mounted) ref.read(cubeLevelSelectViewModelProvider).load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(cubeLevelSelectViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.cubeMode)),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecorativeBackdrop(glowColor: AppColors.accent),
          ),
          if (vm.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (vm.error != null)
            Center(child: Text(strings.loadError))
          else
            ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: vm.levels.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => _CubeLevelCard(
                choice: vm.levels[index],
                index: index,
                strings: strings,
                onPlay: () => _play(vm.levels[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _CubeLevelCard extends StatelessWidget {
  final CubeLevelChoice choice;
  final int index;
  final AppStrings strings;
  final VoidCallback onPlay;

  const _CubeLevelCard({
    required this.choice,
    required this.index,
    required this.strings,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onPlay,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(
              color: choice.completed ? AppColors.primary : AppColors.outline,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.view_in_ar,
                  color: AppColors.accent, size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${strings.cubeMode} ${index + 1}',
                        style: text.titleMedium),
                    if (choice.best != null)
                      Text('${strings.best}: ${choice.best!.points} pts',
                          style: text.bodySmall
                              ?.copyWith(color: AppColors.accent)),
                  ],
                ),
              ),
              Icon(
                choice.completed ? Icons.check_circle : Icons.play_arrow,
                color: choice.completed
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
