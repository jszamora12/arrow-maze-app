import 'package:flutter/material.dart';

import '../../../../domain/cube/cube_arrow.dart';
import '../../../../domain/value_objects/direction.dart';
import '../../theme/app_tokens.dart';
import 'cube_geometry.dart';

/// Dibuja la flecha que se está despejando como una **serpiente proyectada en
/// 3D por encima del cubo**: avanza en la dirección de su cabeza y se sale del
/// cubo hacia el horizonte, mientras su cuerpo la sigue cruzando las costuras.
///
/// Se dibuja en un overlay (no recortado por cara) que llena la caja del cubo
/// (`size × 2`), proyectando cada celda con la MISMA matriz que usa `CubeView`
/// para las caras, de modo que la serpiente encaja con el cubo. El "riel" es el
/// cuerpo de la flecha más una extensión recta desde la cabeza que se prolonga
/// fuera de la cara; la ventana visible se desliza por ese riel según
/// [progress] (animación tipo oruga, como el disparo 2D).
class CubeFlightPainter extends CustomPainter {
  final double size; // arista del cubo (la caja es size × 2)
  final double rotX;
  final double rotY;
  final int n;
  final CubeArrow arrow;
  final double progress;

  const CubeFlightPainter({
    required this.size,
    required this.rotX,
    required this.rotY,
    required this.n,
    required this.arrow,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final rail = _railScreenPoints();
    final bodyLen = arrow.length;

    // La extensión tiene (rail.length - bodyLen) celdas; la ventana se desliza
    // desde el cuerpo hasta quedar toda en la extensión (fuera de la cara).
    final extension = rail.length - bodyLen;
    final start = progress * extension;

    final points = [
      for (var j = 0; j < bodyLen; j++) _at(rail, start + j),
    ];
    if (points.length < 2) {
      // Cuerpo de una sola celda: un tramo corto para que se vea la cabeza.
      points.insert(0, _at(rail, start - 0.6));
    }

    final color = AppColors.arrowColor(arrow.colorIndex);
    final cell = size / n;
    final stroke = cell * BoardTokens.arrowStrokeFactor;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke * BoardTokens.glowWidthFactor
      ..color = color.withValues(alpha: BoardTokens.glowAlpha)
      ..maskFilter =
          const MaskFilter.blur(BlurStyle.normal, BoardTokens.glowBlurSigma);
    final body = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawPath(path, glow);
    canvas.drawPath(path, body);

    // Punta triangular orientada según la tangente del riel en la cabeza.
    final tip = points.last;
    final behind = points[points.length - 2];
    _paintHead(canvas, tip, tip - behind, color, cell);
  }

  /// Proyecta cada celda del riel (cuerpo + extensión) a coordenadas de pantalla
  /// dentro de la caja `size × 2`, usando la misma matriz que `CubeView`.
  List<Offset> _railScreenPoints() {
    final rail = <Offset>[];

    // Cuerpo (cola → cabeza).
    for (final c in arrow.body) {
      rail.add(_project(c.face, c.row.toDouble(), c.col.toDouble()));
    }

    // Extensión recta desde la cabeza en su dirección (puede salirse de la cara).
    final head = arrow.head;
    final (dRow, dCol) = _delta(arrow.direction);
    for (var i = 1; i <= n + 2; i++) {
      rail.add(_project(
        head.face,
        (head.row + dRow * i).toDouble(),
        (head.col + dCol * i).toDouble(),
      ));
    }
    return rail;
  }

  /// Punto de pantalla del centro de la celda `(row, col)` de [face] (row/col
  /// pueden salirse de `[0, n)` para la extensión).
  Offset _project(CubeFace face, double row, double col) {
    final m = CubeGeometry.faceMatrix(
        face, size, rotX, rotY, CubeGeometry.defaultPerspective);
    // Punto local de la cara (centrado, como el Transform de CubeView).
    final lx = (col + 0.5) / n * size - size / 2;
    final ly = (row + 0.5) / n * size - size / 2;
    final s = m.storage; // 4×4 en column-major
    final x = s[0] * lx + s[4] * ly + s[12];
    final y = s[1] * lx + s[5] * ly + s[13];
    final w = s[3] * lx + s[7] * ly + s[15];
    return Offset(size + x / w, size + y / w);
  }

  Offset _at(List<Offset> rail, double pos) {
    if (pos <= 0) return rail.first;
    if (pos >= rail.length - 1) return rail.last;
    final i = pos.floor();
    return Offset.lerp(rail[i], rail[i + 1], pos - i)!;
  }

  void _paintHead(Canvas canvas, Offset tip, Offset dir, Color color, double cell) {
    final unit = dir.distance == 0 ? const Offset(1, 0) : dir / dir.distance;
    final normal = Offset(-unit.dy, unit.dx);
    final length =
        cell * (BoardTokens.headTipFactor - BoardTokens.headBaseFactor);
    final halfWidth = cell * BoardTokens.headHalfWidthFactor;

    final apex = tip + unit * length;
    final triangle = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(tip.dx + normal.dx * halfWidth, tip.dy + normal.dy * halfWidth)
      ..lineTo(tip.dx - normal.dx * halfWidth, tip.dy - normal.dy * halfWidth)
      ..close();
    canvas.drawPath(triangle, Paint()..color = color);
  }

  (int, int) _delta(Direction direction) => switch (direction) {
        Direction.up => (-1, 0),
        Direction.down => (1, 0),
        Direction.left => (0, -1),
        Direction.right => (0, 1),
      };

  @override
  bool shouldRepaint(CubeFlightPainter old) =>
      old.progress != progress ||
      old.arrow != arrow ||
      old.rotX != rotX ||
      old.rotY != rotY ||
      old.size != size;
}
