import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/entities/arrow.dart';
import '../../../domain/entities/cell.dart';
import '../../../domain/value_objects/arrow_id.dart';
import '../../../domain/value_objects/direction.dart';
import '../../../domain/value_objects/position.dart';
import '../neon_palette.dart';

/// El tablero completo: tiles (forma posiblemente irregular) y flechas
/// serpiente en neón. Tocar una flecha la dispara; mantenerla pulsada la
/// rota (acción con penitencia).
class BoardWidget extends StatelessWidget {
  final List<Cell> tiles;
  final List<Arrow> arrows;
  final ArrowId? blockedArrowId;
  final void Function(Position) onCellTap;
  final void Function(Position) onCellLongPress;

  const BoardWidget({
    super.key,
    required this.tiles,
    required this.arrows,
    required this.onCellTap,
    required this.onCellLongPress,
    this.blockedArrowId,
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

    return AspectRatio(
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
          child: CustomPaint(
            size: Size(cols * cellSize, rows * cellSize),
            painter: _BoardPainter(
              tiles: tiles,
              arrows: arrows,
              blockedArrowId: blockedArrowId,
              minRow: minRow,
              minCol: minCol,
              cellSize: cellSize,
            ),
          ),
        );
      }),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final List<Cell> tiles;
  final List<Arrow> arrows;
  final ArrowId? blockedArrowId;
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
  }

  void _paintTiles(Canvas canvas) {
    final fill = Paint()..style = PaintingStyle.fill;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = NeonPalette.tileBorder;

    for (final tile in tiles) {
      final rect = Rect.fromCenter(
        center: _center(tile.position),
        width: cellSize - 4,
        height: cellSize - 4,
      );
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cellSize * 0.18));
      fill.color = tile.isTraversable ? NeonPalette.tile : NeonPalette.wall;
      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, border);
    }
  }

  void _paintArrow(Canvas canvas, Arrow arrow) {
    final isBlocked = arrow.id == blockedArrowId;
    final color =
        isBlocked ? Colors.white : NeonPalette.arrowColor(arrow.colorIndex);
    final stroke = cellSize * 0.32;

    final path = Path();
    final centers = arrow.body.map(_center).toList();
    path.moveTo(centers.first.dx, centers.first.dy);
    for (final c in centers.skip(1)) {
      path.lineTo(c.dx, c.dy);
    }
    // Extiende la línea desde la cabeza hacia su dirección, hasta la base
    // de la punta triangular.
    final headBase = _center(arrow.head) + _delta(arrow.direction) * (cellSize * 0.22);
    path.lineTo(headBase.dx, headBase.dy);

    // Glow: el mismo trazo, más ancho y difuminado, debajo.
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke * 1.9
      ..color = color.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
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

  /// Punta triangular en la celda de la cabeza, apuntando a su dirección.
  void _paintHead(Canvas canvas, Arrow arrow, Color color) {
    final center = _center(arrow.head);
    final dir = _delta(arrow.direction);
    final normal = Offset(-dir.dy, dir.dx);

    final tip = center + dir * (cellSize * 0.46);
    final baseCenter = center + dir * (cellSize * 0.10);
    final halfWidth = cellSize * 0.30;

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
      oldDelegate.cellSize != cellSize;
}
