import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/entities/arrow.dart';
import '../../../domain/entities/cell.dart';
import '../../../domain/value_objects/arrow_id.dart';
import '../../../domain/value_objects/direction.dart';
import '../../../domain/value_objects/position.dart';
import '../theme/app_tokens.dart';

/// El tablero completo: un plano continuo con dot-grid sutil donde las celdas
/// existen, y flechas serpiente de trazo fino en neón. Tocar una flecha la
/// dispara; mantenerla pulsada la rota (acción con penitencia). Soporta
/// pinch-to-zoom y pan (InteractiveViewer).
class BoardWidget extends StatefulWidget {
  final List<Cell> tiles;
  final List<Arrow> arrows;
  final ArrowId? blockedArrowId;
  final void Function(Position) onCellTap;
  final void Function(Position) onCellLongPress;

  /// Flecha en vuelo (salida en vivo o replay) y su progreso 0..1 a lo largo
  /// de su propio cuerpo (animación oruga / path-following).
  final Arrow? flyingArrow;
  final double flightProgress;

  const BoardWidget({
    super.key,
    required this.tiles,
    required this.arrows,
    required this.onCellTap,
    required this.onCellLongPress,
    this.blockedArrowId,
    this.flyingArrow,
    this.flightProgress = 0,
  });

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget>
    with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _resetController = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );
  Animation<Matrix4>? _resetTween;
  bool _isTransformed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransformChanged);
    _resetController.addListener(() {
      final tween = _resetTween;
      if (tween != null) _transform.value = tween.value;
    });
  }

  void _onTransformChanged() {
    final transformed = !_transform.value.isIdentity();
    if (transformed != _isTransformed) {
      setState(() => _isTransformed = transformed);
    }
  }

  /// Vuelve suavemente a escala 1.0 centrada (doble-tap o botón de reset).
  void _resetView() {
    _resetTween = Matrix4Tween(
      begin: _transform.value,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(
      parent: _resetController,
      curve: Curves.easeOutCubic,
    ));
    _resetController.forward(from: 0);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransformChanged);
    _transform.dispose();
    _resetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tiles = widget.tiles;
    if (tiles.isEmpty) return const SizedBox.shrink();

    final minRow = tiles.map((t) => t.position.row).reduce(math.min);
    final maxRow = tiles.map((t) => t.position.row).reduce(math.max);
    final minCol = tiles.map((t) => t.position.col).reduce(math.min);
    final maxCol = tiles.map((t) => t.position.col).reduce(math.max);
    final rows = maxRow - minRow + 1;
    final cols = maxCol - minCol + 1;

    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _transform,
          minScale: BoardTokens.minScale,
          maxScale: BoardTokens.maxScale,
          boundaryMargin: const EdgeInsets.all(BoardTokens.viewerMargin),
          child: AspectRatio(
            aspectRatio: cols / rows,
            child: LayoutBuilder(builder: (context, constraints) {
              final cellSize = math.min(
                constraints.maxWidth / cols,
                constraints.maxHeight / rows,
              );

              Position positionAt(Offset local) => Position(
                    (local.dy ~/ cellSize) + minRow,
                    (local.dx ~/ cellSize) + minCol,
                  );

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) =>
                    widget.onCellTap(positionAt(details.localPosition)),
                onLongPressStart: (details) =>
                    widget.onCellLongPress(positionAt(details.localPosition)),
                // Solo se registra cuando la vista está transformada: así el
                // tap de disparo no paga la espera del detector de doble-tap
                // en el estado normal del tablero.
                onDoubleTap: _isTransformed ? _resetView : null,
                child: ClipRect(
                  child: CustomPaint(
                    size: Size(cols * cellSize, rows * cellSize),
                    painter: _BoardPainter(
                      tiles: tiles,
                      arrows: widget.arrows,
                      blockedArrowId: widget.blockedArrowId,
                      flyingArrow: widget.flyingArrow,
                      flightProgress: widget.flightProgress,
                      minRow: minRow,
                      minCol: minCol,
                      cellSize: cellSize,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        // Botón de reset de vista: sutil siempre, protagonista al transformar.
        Positioned(
          right: AppSpacing.sm,
          bottom: AppSpacing.sm,
          child: AnimatedOpacity(
            duration: AppDurations.fast,
            opacity: _isTransformed ? 1.0 : 0.35,
            child: IconButton.filledTonal(
              tooltip: 'Reset',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceRaised,
                foregroundColor: AppColors.textPrimary,
              ),
              onPressed: _isTransformed ? _resetView : null,
              icon: const Icon(Icons.center_focus_strong, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}

class _BoardPainter extends CustomPainter {
  final List<Cell> tiles;
  final List<Arrow> arrows;
  final ArrowId? blockedArrowId;
  final Arrow? flyingArrow;
  final double flightProgress;
  final int minRow;
  final int minCol;
  final double cellSize;

  _BoardPainter({
    required this.tiles,
    required this.arrows,
    required this.blockedArrowId,
    required this.minRow,
    required this.minCol,
    required this.cellSize,
    this.flyingArrow,
    this.flightProgress = 0,
  });

  Offset _center(Position p) => Offset(
        (p.col - minCol + 0.5) * cellSize,
        (p.row - minRow + 0.5) * cellSize,
      );

  @override
  void paint(Canvas canvas, Size size) {
    _paintTiles(canvas);
    for (final arrow in arrows) {
      _paintArrow(canvas, arrow);
    }
    final flying = flyingArrow;
    if (flying != null) {
      _paintCaterpillar(canvas, size, flying, flightProgress);
    }
  }

  /// Animación "oruga": la flecha recorre su PROPIO cuerpo curvo extendido en
  /// la dirección de salida — posición y orientación siguen la curva vía
  /// [Path.computeMetrics] + [PathMetric.getTangentForOffset]. Una flecha en
  /// U se desenrosca siguiendo la U, nunca se teletransporta en línea recta.
  void _paintCaterpillar(
    Canvas canvas,
    Size size,
    Arrow arrow,
    double progress,
  ) {
    final color = AppColors.arrowColor(arrow.colorIndex);
    final stroke = cellSize * BoardTokens.arrowStrokeFactor;

    // Riel completo: cola → cabeza → extensión recta fuera del lienzo.
    final centers = arrow.body.map(_center).toList();
    final exitDelta = _delta(arrow.direction);
    final extensionLength = size.longestSide + cellSize * 2;
    final railEnd = centers.last + exitDelta * extensionLength;

    final rail = Path()..moveTo(centers.first.dx, centers.first.dy);
    for (final c in centers.skip(1)) {
      rail.lineTo(c.dx, c.dy);
    }
    rail.lineTo(railEnd.dx, railEnd.dy);

    final metric = rail.computeMetrics().first;
    final totalLength = metric.length;
    // Largo visible del cuerpo sobre el riel (flechas de 1 celda: un tramo corto).
    final bodyLength = math.max(
      totalLength - extensionLength,
      cellSize * 0.35,
    );

    // La cola avanza de 0 al final del riel; la ventana visible es
    // [tail, tail + cuerpo], recortada al riel (la cabeza sale primero).
    final tailOffset = progress * totalLength;
    final headOffset = math.min(tailOffset + bodyLength, totalLength);
    if (tailOffset >= totalLength) return;

    final visible = metric.extractPath(tailOffset, headOffset);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke * BoardTokens.glowWidthFactor
      ..color = color.withValues(alpha: BoardTokens.glowAlpha)
      ..maskFilter =
          const MaskFilter.blur(BlurStyle.normal, BoardTokens.glowBlurSigma);
    canvas.drawPath(visible, glow);

    final body = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawPath(visible, body);

    // La punta se orienta con la TANGENTE del riel en la posición de la
    // cabeza: al doblar una esquina del cuerpo, gira con la curva.
    final tangent = metric.getTangentForOffset(headOffset);
    if (tangent != null) {
      _paintHeadAt(canvas, tangent.position, tangent.vector, color);
    }
  }

  /// Punta triangular en [tip] orientada según [direction] (vector unitario).
  void _paintHeadAt(Canvas canvas, Offset tip, Offset direction, Color color) {
    final dir = direction.distance == 0
        ? const Offset(0, -1)
        : direction / direction.distance;
    final normal = Offset(-dir.dy, dir.dx);
    final length = cellSize *
        (BoardTokens.headTipFactor - BoardTokens.headBaseFactor);
    final halfWidth = cellSize * BoardTokens.headHalfWidthFactor;

    final apex = tip + dir * length;
    final triangle = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(tip.dx + normal.dx * halfWidth, tip.dy + normal.dy * halfWidth)
      ..lineTo(tip.dx - normal.dx * halfWidth, tip.dy - normal.dy * halfWidth)
      ..close();

    canvas.drawPath(triangle, Paint()..color = color);
  }

  /// Las celdas de suelo son un punto sutil (dot-grid): el tablero se lee
  /// como un plano continuo, no como cajas. Solo las paredes son sólidas.
  void _paintTiles(Canvas canvas) {
    final dot = Paint()..color = AppColors.dotGrid;
    final wallFill = Paint()..color = AppColors.wall;
    final wallBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.wallBorder;

    for (final tile in tiles) {
      final center = _center(tile.position);
      if (tile.isTraversable) {
        canvas.drawCircle(center, cellSize * BoardTokens.dotRadiusFactor, dot);
      } else {
        final rect = Rect.fromCenter(
          center: center,
          width: cellSize - BoardTokens.wallInset * 2,
          height: cellSize - BoardTokens.wallInset * 2,
        );
        final rrect = RRect.fromRectAndRadius(
          rect,
          Radius.circular(cellSize * BoardTokens.wallRadiusFactor),
        );
        canvas.drawRRect(rrect, wallFill);
        canvas.drawRRect(rrect, wallBorder);
      }
    }
  }

  void _paintArrow(Canvas canvas, Arrow arrow) {
    final isBlocked = arrow.id == blockedArrowId;
    final color =
        isBlocked ? Colors.white : AppColors.arrowColor(arrow.colorIndex);
    final stroke = cellSize * BoardTokens.arrowStrokeFactor;

    final path = Path();
    final centers = arrow.body.map(_center).toList();
    path.moveTo(centers.first.dx, centers.first.dy);
    for (final c in centers.skip(1)) {
      path.lineTo(c.dx, c.dy);
    }
    // Extiende la línea desde la cabeza hasta la base de la punta triangular.
    final headBase = _center(arrow.head) +
        _delta(arrow.direction) * (cellSize * BoardTokens.headBaseFactor);
    path.lineTo(headBase.dx, headBase.dy);

    // Glow sutil debajo del trazo.
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke * BoardTokens.glowWidthFactor
      ..color = color.withValues(alpha: BoardTokens.glowAlpha)
      ..maskFilter =
          const MaskFilter.blur(BlurStyle.normal, BoardTokens.glowBlurSigma);
    canvas.drawPath(path, glow);

    final body = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawPath(path, body);

    _paintHead(canvas, arrow, color);
  }

  /// Punta triangular clara en la celda de la cabeza.
  void _paintHead(Canvas canvas, Arrow arrow, Color color) {
    final center = _center(arrow.head);
    final dir = _delta(arrow.direction);
    final normal = Offset(-dir.dy, dir.dx);

    final tip = center + dir * (cellSize * BoardTokens.headTipFactor);
    final baseCenter = center + dir * (cellSize * BoardTokens.headBaseFactor);
    final halfWidth = cellSize * BoardTokens.headHalfWidthFactor;

    final triangle = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(baseCenter.dx + normal.dx * halfWidth,
          baseCenter.dy + normal.dy * halfWidth)
      ..lineTo(baseCenter.dx - normal.dx * halfWidth,
          baseCenter.dy - normal.dy * halfWidth)
      ..close();

    canvas.drawPath(triangle, Paint()..color = color);
  }

  Offset _delta(Direction direction) => switch (direction) {
        Direction.up => const Offset(0, -1),
        Direction.down => const Offset(0, 1),
        Direction.left => const Offset(-1, 0),
        Direction.right => const Offset(1, 0),
      };

  @override
  bool shouldRepaint(_BoardPainter oldDelegate) =>
      oldDelegate.arrows != arrows ||
      oldDelegate.blockedArrowId != blockedArrowId ||
      oldDelegate.flyingArrow != flyingArrow ||
      oldDelegate.flightProgress != flightProgress ||
      oldDelegate.cellSize != cellSize;
}
