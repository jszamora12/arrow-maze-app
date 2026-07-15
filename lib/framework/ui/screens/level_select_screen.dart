import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../adapters/viewmodels/level_select_view_model.dart';
import '../../../domain/value_objects/difficulty.dart';
import '../../i18n/app_strings.dart';
import '../../routes/app_routes.dart';
import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';

/// Mapa de progresión (journey map): los niveles sobre un camino serpenteante
/// vertical. Tocar un nodo desbloqueado abre la card del nivel.
class LevelSelectScreen extends ConsumerStatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  ConsumerState<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends ConsumerState<LevelSelectScreen> {
  static const double _nodeSpacing = 132;
  static const double _topPadding = 48;
  static const double _bottomPadding = 64;

  final _scroll = ScrollController();
  bool _autoScrolled = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double _yFor(int index, int totalNodes) {
    final mapHeight = _topPadding + totalNodes * _nodeSpacing + _bottomPadding;
    return mapHeight - _bottomPadding - (index * _nodeSpacing);
  }

  double _xFor(int index, double width) =>
      width * (0.5 + 0.36 * math.sin(index * 1.35));

  void _autoScrollToCurrent(LevelSelectViewModel vm) {
    if (_autoScrolled || vm.nodes.isEmpty || !_scroll.hasClients) return;
    _autoScrolled = true;
    final target = (_yFor(vm.currentIndex, vm.nodes.length) - 300)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final vm = ref.watch(levelSelectViewModelProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) => _autoScrollToCurrent(vm));

    return Scaffold(
      appBar: AppBar(title: Text(strings.selectLevel)),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.5,
            colors: [
              AppColors.surfaceRaised,
              AppColors.background,
            ],
          ),
        ),
        child: Builder(builder: (context) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null) {
          return Center(child: Text(strings.loadError));
        }

        final mapHeight =
            _topPadding + vm.nodes.length * _nodeSpacing + _bottomPadding;

        return LayoutBuilder(builder: (context, constraints) {
          final width = constraints.maxWidth;
          final points = [
            for (var i = 0; i < vm.nodes.length; i++)
              Offset(_xFor(i, width), _yFor(i, vm.nodes.length)),
          ];
          final lastCompleted =
              vm.nodes.lastIndexWhere((node) => node.completed);

          return SingleChildScrollView(
            controller: _scroll,
            child: SizedBox(
              width: width,
              height: mapHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _JourneyPathPainter(
                        points: points,
                        completedUpTo: lastCompleted,
                      ),
                    ),
                  ),
                  for (var i = 0; i < vm.nodes.length; i++)
                    Positioned(
                      left: points[i].dx - _JourneyNodeWidget.radius,
                      top: points[i].dy - _JourneyNodeWidget.radius,
                      // Perspectiva sutil: al alejarse del eje central del
                      // camino, el nodo se percibe ligeramente más lejano.
                      child: Transform.scale(
                        scale: 1.0 -
                            0.10 * ((points[i].dx - width / 2).abs() /
                                (width * 0.36)),
                        child: _JourneyNodeWidget(
                          node: vm.nodes[i],
                          onTap: vm.nodes[i].unlocked
                              ? () => _showLevelCard(vm.nodes[i])
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        });
      }),
      ),
    );
  }

  Future<void> _showLevelCard(JourneyNode node) async {
    final strings = ref.read(stringsProvider);
    final played = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadii.lg + 8)),
      ),
      builder: (sheetContext) =>
          _LevelCard(node: node, strings: strings),
    );

    if (played == true && mounted) {
      // Los niveles 3D (cubo) usan su propia pantalla; el resto, la plana.
      await Navigator.pushNamed(
        context,
        node.level.is3d ? AppRoutes.cubeGame : AppRoutes.game,
        arguments: GameArgs(node.level.id),
      );
      // Al volver de jugar, refresca desbloqueos y récords.
      ref.invalidate(levelSelectViewModelProvider);
    }
  }
}

/// Card modal del nivel: stats + jugar + info de la fórmula de puntuación.
class _LevelCard extends StatelessWidget {
  final JourneyNode node;
  final AppStrings strings;

  const _LevelCard({required this.node, required this.strings});

  String _difficultyLabel() => switch (node.level.difficulty) {
        Difficulty.easy => strings.difficultyEasy,
        Difficulty.medium => strings.difficultyMedium,
        Difficulty.hard => strings.difficultyHard,
      };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final best = node.best;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${strings.level} ${node.level.number}',
                    style: text.headlineMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Text(_difficultyLabel(), style: text.bodySmall),
                ),
                IconButton(
                  tooltip: strings.scoreInfoTitle,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: AppColors.surfaceRaised,
                      title: Text(strings.scoreInfoTitle,
                          style: text.titleMedium),
                      content: Text(strings.scoreInfoBody,
                          style: text.bodyMedium),
                    ),
                  ),
                  icon: const Icon(Icons.info_outline,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (best != null) ...[
              _StatRow(
                icon: Icons.emoji_events_outlined,
                label: strings.best,
                value: '${best.points}',
                valueColor: AppColors.accent,
              ),
              const SizedBox(height: AppSpacing.sm),
              _StatRow(
                icon: Icons.touch_app_outlined,
                label: strings.moves,
                value: '${best.moves}',
              ),
              const SizedBox(height: AppSpacing.sm),
              _StatRow(
                icon: Icons.schedule_outlined,
                label: strings.time,
                value: '${best.time.inSeconds}s',
              ),
            ] else
              Text(strings.noRecordYet, style: text.bodySmall),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              icon: Icons.play_arrow,
              label: strings.play,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: AppTextSizes.title, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: text.bodyMedium)),
        Text(
          value,
          style: text.titleMedium?.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Nodo del mapa con sus tres estados (completado / actual / bloqueado).
class _JourneyNodeWidget extends StatelessWidget {
  static const double radius = 42;

  final JourneyNode node;
  final VoidCallback? onTap;

  const _JourneyNodeWidget({required this.node, this.onTap});

  int _calculateStars(int points) {
    if (points >= 1500) return 3;
    if (points >= 1000) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final Widget circle;
    if (node.completed) {
      final starsCount = node.best != null ? _calculateStars(node.best!.points) : 1;
      circle = _circle(
        fill: AppColors.primary,
        border: Colors.white.withValues(alpha: 0.7),
        glowColor: AppColors.primary.withValues(alpha: 0.6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star_rounded,
                  color: i < starsCount ? Colors.amber : Colors.black26,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text('${node.level.number}',
                style: text.titleMedium?.copyWith(height: 1.0, color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    } else if (node.isCurrent) {
      circle = _PulsingHalo(
        child: _circle(
          fill: AppColors.accent,
          border: Colors.white,
          glowColor: AppColors.accent,
          child: Center(
            child: Text(
              '${node.level.number}',
              style: text.headlineMedium?.copyWith(
                color: AppColors.background,
                height: 1.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    } else {
      circle = _circle(
        fill: Colors.grey.shade800,
        border: Colors.grey.shade600,
        glowColor: Colors.transparent,
        child: const Center(
          child: Icon(Icons.lock_outline,
              color: Colors.white38, size: 22),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: radius * 2 + 20, // Ancho extra para las 3 estrellas
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: radius * 2, height: radius * 2, child: circle),
            if (node.best != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: AppColors.outline),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${node.best!.points} pts',
                    style: text.labelMedium?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Nodo con relieve fake-3D: gradiente luz-arriba/sombra-abajo, sombra
  /// proyectada bajo el nodo y un brillo especular sutil en el borde superior.
  Widget _circle({
    required Color fill,
    required Color border,
    required Color glowColor,
    required Widget child,
  }) =>
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Color.lerp(fill, Colors.white, 0.35)!,
              fill,
              Color.lerp(fill, Colors.black, 0.45)!,
            ],
            stops: const [0.0, 0.6, 1.0],
            center: const Alignment(-0.2, -0.3),
          ),
          shape: BoxShape.circle,
          border: Border.all(color: border, width: 2.5),
          boxShadow: [
            if (glowColor != Colors.transparent)
              BoxShadow(
                color: glowColor,
                blurRadius: 12,
                spreadRadius: 2,
              ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              offset: const Offset(2, 6),
              blurRadius: 10,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.25),
              offset: const Offset(-1, -1),
              blurRadius: 2,
            ),
          ],
        ),
        child: child,
      );
}

/// Halo pulsante del nodo actual.
class _PulsingHalo extends StatefulWidget {
  final Widget child;

  const _PulsingHalo({required this.child});

  @override
  State<_PulsingHalo> createState() => _PulsingHaloState();
}

class _PulsingHaloState extends State<_PulsingHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.20 + 0.25 * t),
                blurRadius: 14 + 10 * t,
                spreadRadius: 1 + 3 * t,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Camino serpenteante que conecta los nodos; el tramo completado se tiñe
/// del color primario.
class _JourneyPathPainter extends CustomPainter {
  final List<Offset> points;
  final int completedUpTo;

  _JourneyPathPainter({required this.points, required this.completedUpTo});

  Path _pathThrough(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i];
      final b = pts[i + 1];
      final midY = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    // Sombra proyectada del camino general
    final shadow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7
      ..color = Colors.black.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(
      _pathThrough([for (final p in points) p + const Offset(3, 6)]),
      shadow,
    );

    // Camino base inactivo
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..color = AppColors.outline.withValues(alpha: 0.4);
    canvas.drawPath(_pathThrough(points), base);

    // Camino completado (Efecto Neón)
    if (completedUpTo >= 1) {
      final completedPath = _pathThrough(points.sublist(0, completedUpTo + 1));
      
      // Resplandor exterior (Glow)
      final doneGlow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 14
        ..color = AppColors.primary.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawPath(completedPath, doneGlow);

      // Línea central sólida
      final doneCore = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5
        ..color = AppColors.primary;
      canvas.drawPath(completedPath, doneCore);
    }
  }

  @override
  bool shouldRepaint(_JourneyPathPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.completedUpTo != completedUpTo;
}
