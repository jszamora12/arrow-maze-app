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
class BoardWidget extends StatelessWidget {
  final List<Cell> tiles;
  final List<Arrow> arrows;
  final ArrowId? blockedArrowId;
  final void Function(Position) onCellTap;
  final void Function(Position) onCellLongPress;

  /// Flecha fantasma del replay de victoria y su desplazamiento en celdas
  /// a lo largo de su dirección.
  final Arrow? ghostArrow;
  final double ghostOffsetCells;

  const BoardWidget({
    super.key,
    required this.tiles,
    required this.arrows,
    required this.onCellTap,
    required this.onCellLongPress,
    this.blockedArrowId,
    this.ghostArrow,
    this.ghostOffsetCells = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();

    final minRow = tiles.map((t) => t.position.row).reduce(math.min);
    final maxRow = tiles.map((t) => t.position.row).reduce(math.max);
    final minCol = tiles.map((t) => t.position.col).reduce(math.min);
    final maxCol = tiles.map((t) => t.position.col).reduce(math.max);
    final rows = maxRow - minRow + 1;
    final cols = maxCol - minCol + 1;

    return InteractiveViewer(
      minScale: BoardTokens.minScale,
      maxScale: BoardTokens.maxScale,
      boundaryMargin: const EdgeInsets.all(AppSpacing.xxl),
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
            onTapUp: (details) => onCellTap(positionAt(details.localPosition)),
            onLongPressStart: (details) =>
                onCellLongPress(positionAt(details.localPosition)),
            child: ClipRect(
              child: CustomPaint(
                size: Size(cols * cellSize, rows * cellSize),
                painter: _BoardPainter(
                  tiles: tiles,
                  arrows: arrows,
                  blockedArrowId: blockedArrowId,
                  ghostArrow: ghostArrow,
                  ghostOffsetCells: ghostOffsetCells,
                  minRow: minRow,
                  minCol: minCol,
                  cellSize: cellSize,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final List<Cell> tiles;
  final List<Arrow> arrows;
  final ArrowId? blockedArrowId;
  final Arrow? ghostArrow;
  final double ghostOffsetCells;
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
    this.ghostArrow,
    this.ghostOffsetCells = 0,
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
    final ghost = ghostArrow;
    if (ghost != null) {
      _paintArrow(
        canvas,
        ghost,
        offset: _delta(ghost.direction) * (ghostOffsetCells * cellSize),
      );
    }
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

  void _paintArrow(Canvas canvas, Arrow arrow, {Offset offset = Offset.zero}) {
    final isBlocked = arrow.id == blockedArrowId;
    final color =
        isBlocked ? Colors.white : AppColors.arrowColor(arrow.colorIndex);
    final stroke = cellSize * BoardTokens.arrowStrokeFactor;

    final path = Path();
    final centers = arrow.body.map((p) => _center(p) + offset).toList();
    path.moveTo(centers.first.dx, centers.first.dy);
    for (final c in centers.skip(1)) {
      path.lineTo(c.dx, c.dy);
    }
    // Extiende la línea desde la cabeza hasta la base de la punta triangular.
    final headBase = _center(arrow.head) +
        offset +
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

    _paintHead(canvas, arrow, color, offset);
  }

  /// Punta triangular clara en la celda de la cabeza.
  void _paintHead(Canvas canvas, Arrow arrow, Color color, Offset offset) {
    final center = _center(arrow.head) + offset;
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
      oldDelegate.ghostArrow != ghostArrow ||
      oldDelegate.ghostOffsetCells != ghostOffsetCells ||
      oldDelegate.cellSize != cellSize;
}
