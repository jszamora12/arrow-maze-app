import 'package:flutter/material.dart';

import '../../../adapters/viewmodels/cube_game_view_model.dart';
import '../../../domain/cube/cube_arrow.dart';
import '../../../domain/cube/cube_face.dart';
import '../../../domain/cube/cube_surface.dart';
import '../../../domain/cube/face_coord.dart';
import '../../../domain/cube/surface_board.dart';
import '../../../domain/entities/game_session.dart';
import '../../../domain/entities/level.dart';
import '../../../domain/value_objects/arrow_id.dart';
import '../../../domain/value_objects/board_id.dart';
import '../../../domain/value_objects/difficulty.dart';
import '../../../domain/value_objects/direction.dart';
import '../../../domain/value_objects/level_config.dart';
import '../../../domain/value_objects/level_id.dart';
import '../theme/app_tokens.dart';
import '../widgets/cube/cube_game_view.dart';

/// **Fase 3 — cubo jugable (demo).** Renderiza una [SurfaceBoard] de ejemplo
/// sobre el cubo rotable: tocar una flecha la dispara (física de superficie),
/// arrastrar rota, y los botones de lupa hacen zoom. Usa un nivel construido en
/// código porque el builder desde JSON llega en la Fase 4.
class CubeGameScreen extends StatefulWidget {
  const CubeGameScreen({super.key});

  @override
  State<CubeGameScreen> createState() => _CubeGameScreenState();
}

class _CubeGameScreenState extends State<CubeGameScreen> {
  late final CubeGameViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = CubeGameViewModel(GameSession(level: _demoLevel(), board: _demoBoard()));
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Cube game (F3)'),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            actions: [
              IconButton(
                tooltip: 'Reset vista',
                icon: const Icon(Icons.center_focus_strong),
                onPressed: _vm.resetView,
              ),
            ],
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: CubeGameView(
                  board: _vm.board,
                  rotX: _vm.rotX,
                  rotY: _vm.rotY,
                  zoom: _vm.zoom,
                  blockedArrowId: _vm.blockedArrowId,
                  flyingArrow: _vm.flyingArrow,
                  flightProgress: _vm.flightProgress,
                  onTapCell: _vm.fireAt,
                  onPanRotate: (delta) => _vm.rotateBy(delta.dx, delta.dy),
                ),
              ),
              Positioned(
                top: AppSpacing.md,
                left: 0,
                right: 0,
                child: _Hud(
                  remainingArrows: _vm.remainingArrows,
                  movesRemaining: _vm.movesRemaining,
                ),
              ),
              if (_vm.isCleared)
                const Positioned(
                  bottom: AppSpacing.xxl,
                  left: 0,
                  right: 0,
                  child: _Banner(
                    text: '¡Cubo despejado! 🎉',
                    color: AppColors.primary,
                  ),
                )
              else if (_vm.isOutOfMoves)
                const Positioned(
                  bottom: AppSpacing.xxl,
                  left: 0,
                  right: 0,
                  child: _Banner(
                    text: 'Sin movimientos',
                    color: AppColors.danger,
                  ),
                ),
              Positioned(
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: Column(
                  children: [
                    _ZoomButton(icon: Icons.zoom_in, onPressed: _vm.zoomIn),
                    const SizedBox(height: AppSpacing.sm),
                    _ZoomButton(icon: Icons.zoom_out, onPressed: _vm.zoomOut),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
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
  final int remainingArrows;
  final int movesRemaining;

  const _Hud({required this.remainingArrows, required this.movesRemaining});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Chip(icon: Icons.explore_outlined, value: '$remainingArrows flechas'),
        const SizedBox(width: AppSpacing.md),
        _Chip(icon: Icons.touch_app_outlined, value: '$movesRemaining mov.'),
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

class _Banner extends StatelessWidget {
  final String text;
  final Color color;

  const _Banner({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: color),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: AppTextSizes.title,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// --- Nivel de demostración (construido en código; el JSON llega en la Fase 4) ---

Level _demoLevel() => Level(
      id: const LevelId('cube-demo'),
      number: 0,
      difficulty: Difficulty.medium,
      boardId: const BoardId('cube-demo'),
      config: const LevelConfig(moveLimit: 30, basePoints: 1000),
    );

SurfaceBoard _demoBoard() => SurfaceBoard(
      id: const BoardId('cube-demo'),
      surface: const CubeSurface(5),
      walls: {const FaceCoord(CubeFace.front, 4, 4)},
      arrows: [
        CubeArrow(
          id: const ArrowId('a1'),
          body: const [
            FaceCoord(CubeFace.front, 2, 2),
            FaceCoord(CubeFace.front, 2, 3),
          ],
          direction: Direction.right,
          colorIndex: 3,
        ),
        CubeArrow(
          id: const ArrowId('a2'),
          body: const [
            FaceCoord(CubeFace.front, 3, 1),
            FaceCoord(CubeFace.front, 2, 1),
          ],
          direction: Direction.up,
          colorIndex: 0,
        ),
        // Flecha multi-cara: el cuerpo cruza de FRONT a RIGHT por la costura.
        CubeArrow(
          id: const ArrowId('a3'),
          body: const [
            FaceCoord(CubeFace.front, 1, 3),
            FaceCoord(CubeFace.front, 1, 4),
            FaceCoord(CubeFace.right, 1, 0),
            FaceCoord(CubeFace.right, 1, 1),
          ],
          direction: Direction.right,
          colorIndex: 5,
        ),
        CubeArrow(
          id: const ArrowId('a4'),
          body: const [
            FaceCoord(CubeFace.top, 2, 1),
            FaceCoord(CubeFace.top, 2, 2),
          ],
          direction: Direction.right,
          colorIndex: 2,
        ),
      ],
    );
