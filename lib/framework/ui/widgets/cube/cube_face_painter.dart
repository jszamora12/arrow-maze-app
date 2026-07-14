import 'package:flutter/material.dart';

import '../../../../domain/cube/cube_arrow.dart';
import '../../../../domain/cube/cube_face.dart';
import '../../../../domain/cube/face_coord.dart';
import '../../../../domain/cube/surface_board.dart';
import '../../../../domain/value_objects/arrow_id.dart';
import '../../../../domain/value_objects/direction.dart';
import '../../theme/app_tokens.dart';

/// Pinta la porción de una [SurfaceBoard] que vive en UNA cara del cubo: el
/// dot-grid de sus celdas, las paredes, y los tramos de las flechas que caen en
/// esta cara (con su glow neón), más la punta si la cabeza está aquí.
///
/// Reutiliza el mismo lenguaje visual del tablero 2D ([BoardTokens]). Como cada
/// cara se dibuja en su propio widget de tamaño `size × size`, un cuerpo que
/// cruza una costura aparece partido entre dos caras que se tocan en la arista,
/// dando continuidad visual sin lógica extra.
class CubeFacePainter extends CustomPainter {
  final CubeFace face;
  final SurfaceBoard board;
  final ArrowId? blockedArrowId;

  const CubeFacePainter({
    required this.face,
    required this.board,
    this.blockedArrowId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / board.n;
    _paintGrid(canvas, cell);
    for (final arrow in board.arrows) {
      _paintArrow(canvas, cell, arrow);
    }
  }

  Offset _center(int row, int col, double cell) =>
      Offset((col + 0.5) * cell, (row + 0.5) * cell);

  void _paintGrid(Canvas canvas, double cell) {
    final dot = Paint()..color = AppColors.dotGrid;
    final wallFill = Paint()..color = AppColors.wall;
    final wallBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.wallBorder;

    for (var row = 0; row < board.n; row++) {
      for (var col = 0; col < board.n; col++) {
        final center = _center(row, col, cell);
        if (board.isWallAt(FaceCoord(face, row, col))) {
          final rect = Rect.fromCenter(
            center: center,
            width: cell - BoardTokens.wallInset * 2,
            height: cell - BoardTokens.wallInset * 2,
          );
          final rrect = RRect.fromRectAndRadius(
            rect,
            Radius.circular(cell * BoardTokens.wallRadiusFactor),
          );
          canvas.drawRRect(rrect, wallFill);
          canvas.drawRRect(rrect, wallBorder);
        } else {
          canvas.drawCircle(
              center, cell * BoardTokens.dotRadiusFactor, dot);
        }
      }
    }
  }

  void _paintArrow(Canvas canvas, double cell, CubeArrow arrow) {
    final isBlocked = arrow.id == blockedArrowId;
    final color =
        isBlocked ? Colors.white : AppColors.arrowColor(arrow.colorIndex);
    final stroke = cell * BoardTokens.arrowStrokeFactor;
    final body = arrow.body;

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke * BoardTokens.glowWidthFactor
      ..color = color.withValues(alpha: BoardTokens.glowAlpha)
      ..maskFilter =
          const MaskFilter.blur(BlurStyle.normal, BoardTokens.glowBlurSigma);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke
      ..color = color;
    final dotPaint = Paint()..color = color;

    // Un punto por cada celda del cuerpo que cae en esta cara (hace visibles las
    // celdas aisladas, p. ej. cuando el cuerpo acaba de cruzar una costura).
    for (final cellCoord in body) {
      if (cellCoord.face != face) continue;
      canvas.drawCircle(
          _center(cellCoord.row, cellCoord.col, cell), stroke * 0.5, dotPaint);
    }

    // Un trazo entre celdas consecutivas del cuerpo que estén AMBAS en la cara.
    for (var i = 0; i < body.length - 1; i++) {
      final a = body[i];
      final b = body[i + 1];
      if (a.face != face || b.face != face) continue;
      final from = _center(a.row, a.col, cell);
      final to = _center(b.row, b.col, cell);
      canvas.drawLine(from, to, glow);
      canvas.drawLine(from, to, line);
    }

    if (arrow.head.face == face) {
      _paintHead(canvas, cell, arrow, color);
    }
  }

  void _paintHead(Canvas canvas, double cell, CubeArrow arrow, Color color) {
    final center = _center(arrow.head.row, arrow.head.col, cell);
    final dir = _delta(arrow.direction);
    final normal = Offset(-dir.dy, dir.dx);

    final tip = center + dir * (cell * BoardTokens.headTipFactor);
    final baseCenter = center + dir * (cell * BoardTokens.headBaseFactor);
    final halfWidth = cell * BoardTokens.headHalfWidthFactor;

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
  bool shouldRepaint(CubeFacePainter old) =>
      old.board != board ||
      old.blockedArrowId != blockedArrowId ||
      old.face != face;
}
