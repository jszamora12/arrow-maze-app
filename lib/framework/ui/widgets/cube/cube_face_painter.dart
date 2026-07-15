import 'package:flutter/material.dart';

import '../../../../domain/cube/cube_arrow.dart';
import '../../../../domain/cube/cube_face.dart';
import '../../../../domain/cube/face_coord.dart';
import '../../../../domain/cube/surface_board.dart';
import '../../../../domain/value_objects/arrow_id.dart';
import '../../../../domain/value_objects/direction.dart';
import '../../theme/app_tokens.dart';

/// Pinta la porción de una [SurfaceBoard] que vive en UNA cara del cubo.
///
/// La cara se dibuja como un panel sólido (tinte + rejilla + borde neón por cara,
/// como en el spike de la Fase 0) para que la forma del cubo se lea con claridad,
/// y encima van las flechas del juego con su glow. Un cuerpo que cruza una
/// costura se dibuja partido entre las caras que toca, pero cada mitad se
/// extiende hasta la arista compartida para que se vea continuo al doblar.
///
/// La flecha que se está despejando NO la pinta este painter: vuela como una
/// serpiente proyectada en 3D por encima del cubo (ver `CubeFlightPainter`), así
/// que puede salir de la cara hacia el horizonte y su cuerpo serpentea cruzando
/// costuras sin que el recorte por cara lo trunque.
class CubeFacePainter extends CustomPainter {
  final CubeFace face;
  final SurfaceBoard board;
  final ArrowId? blockedArrowId;

  /// Cuánto mira la cara a la cámara (0 = de canto, 1 = de frente). Se usa para
  /// una atenuación sutil por profundidad: las caras más de canto se oscurecen
  /// un poco, dando volumen sin tapar el contenido.
  final double frontFacing;

  const CubeFacePainter({
    required this.face,
    required this.board,
    this.blockedArrowId,
    this.frontFacing = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / board.n;
    _paintFace(canvas, size, cell);
    for (final arrow in board.arrows) {
      _paintArrow(canvas, cell, arrow);
    }
    // Velo de profundidad (oclusión sutil): apenas perceptible de frente,
    // oscurece las caras laterales conforme se ponen de canto.
    final veil = (1 - frontFacing.clamp(0.0, 1.0)) * 0.25;
    if (veil > 0.01) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.black.withValues(alpha: veil),
      );
    }
  }

  Offset _center(FaceCoord c, double cell) =>
      Offset((c.col + 0.5) * cell, (c.row + 0.5) * cell);

  // --- Estructura de la cara (forma del cubo) ---

  void _paintFace(Canvas canvas, Size size, double cell) {
    final accent = _faceColor(face);
    final rect = Offset.zero & size;

    // Tinte de la cara: la distingue del fondo negro → el cubo se lee sólido.
    canvas.drawRect(rect, Paint()..color = accent.withValues(alpha: 0.12));

    // Rejilla.
    final grid = Paint()
      ..color = accent.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    for (var i = 1; i < board.n; i++) {
      final x = i * cell;
      final y = i * cell;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Paredes.
    final wallFill = Paint()..color = AppColors.wall;
    final wallBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.wallBorder;
    for (var row = 0; row < board.n; row++) {
      for (var col = 0; col < board.n; col++) {
        if (!board.isWallAt(FaceCoord(face, row, col))) continue;
        final wallRect = Rect.fromCenter(
          center: _center(FaceCoord(face, row, col), cell),
          width: cell - BoardTokens.wallInset * 2,
          height: cell - BoardTokens.wallInset * 2,
        );
        final rrect = RRect.fromRectAndRadius(
          wallRect,
          Radius.circular(cell * BoardTokens.wallRadiusFactor),
        );
        canvas.drawRRect(rrect, wallFill);
        canvas.drawRRect(rrect, wallBorder);
      }
    }

    // Borde/arista neón de la cara.
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = accent.withValues(alpha: 0.85);
    canvas.drawRect(
      Rect.fromLTWH(1.25, 1.25, size.width - 2.5, size.height - 2.5),
      border,
    );
  }

  // --- Flechas ---

  void _paintArrow(
    Canvas canvas,
    double cell,
    CubeArrow arrow, {
    double opacity = 1,
    Offset slide = Offset.zero,
  }) {
    final isBlocked = arrow.id == blockedArrowId;
    final base = isBlocked ? Colors.white : AppColors.arrowColor(arrow.colorIndex);
    final stroke = cell * BoardTokens.arrowStrokeFactor;
    final body = arrow.body;

    Offset ctr(FaceCoord c) => _center(c, cell) + slide;

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke * BoardTokens.glowWidthFactor
      ..color = base.withValues(alpha: BoardTokens.glowAlpha * opacity)
      ..maskFilter =
          const MaskFilter.blur(BlurStyle.normal, BoardTokens.glowBlurSigma);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke
      ..color = base.withValues(alpha: opacity);

    void segment(Offset from, Offset to) {
      canvas.drawLine(from, to, glow);
      canvas.drawLine(from, to, line);
    }

    for (var i = 0; i < body.length - 1; i++) {
      final a = body[i];
      final b = body[i + 1];
      final aOn = a.face == face;
      final bOn = b.face == face;

      if (aOn && bOn) {
        segment(ctr(a), ctr(b));
      } else if (aOn) {
        // Sale de esta cara hacia [b]: extiende hasta la arista compartida.
        final dir = _directionTo(a, b);
        if (dir != null) segment(ctr(a), ctr(a) + _delta(dir) * (cell / 2));
      } else if (bOn) {
        // Entra a esta cara en [b] desde [a]: arranca en la arista compartida.
        final dir = _directionTo(b, a);
        if (dir != null) segment(ctr(b) + _delta(dir) * (cell / 2), ctr(b));
      }
    }

    if (arrow.head.face == face) {
      _paintHead(canvas, cell, arrow, base.withValues(alpha: opacity), slide);
    }
  }

  /// Dirección local sobre la cara de [from] que lleva a la celda vecina [to]
  /// (cruzando la costura si hace falta), o `null` si no son vecinas.
  Direction? _directionTo(FaceCoord from, FaceCoord to) {
    for (final dir in Direction.values) {
      if (board.surface.step(from, dir).coord == to) return dir;
    }
    return null;
  }

  void _paintHead(
      Canvas canvas, double cell, CubeArrow arrow, Color color, Offset slide) {
    final center = _center(arrow.head, cell) + slide;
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

  /// Color de acento de cada cara (mismo criterio que el spike de la Fase 0).
  Color _faceColor(CubeFace face) => switch (face) {
        CubeFace.front => AppColors.arrowPalette[3], // cian
        CubeFace.back => AppColors.arrowPalette[2], // rosa
        CubeFace.right => AppColors.arrowPalette[5], // naranja
        CubeFace.left => AppColors.arrowPalette[0], // verde
        CubeFace.top => AppColors.arrowPalette[4], // púrpura
        CubeFace.bottom => AppColors.arrowPalette[6], // rojo
      };

  // El tablero se muta en el sitio (al despejar una flecha), así que la
  // identidad no basta para detectar cambios: se repinta en cada rebuild (el
  // cubo es pequeño y solo se reconstruye ante una acción o un fotograma).
  @override
  bool shouldRepaint(CubeFacePainter old) => true;
}
