import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/cube/cube_arrow.dart';
import '../../../../domain/cube/face_coord.dart';
import '../../../../domain/cube/surface_board.dart';
import '../../../../domain/value_objects/arrow_id.dart';
import 'cube_face_painter.dart';
import 'cube_flight_painter.dart';
import 'cube_geometry.dart';
import 'cube_view.dart';

/// El cubo **jugable**: renderiza cada cara de la [SurfaceBoard] con su painter,
/// enruta el tap a la celda `(cara, fila, col)` correcta y rota con el arrastre.
///
/// El hit-testing del tap es nativo: como cada cara es un widget real, Flutter
/// transforma las coordenadas del toque a través de la matriz 3D de la cara, así
/// que `localPosition` ya llega en el espacio de esa cara. Un tap firme dispara;
/// un arrastre rota (el árbitro de gestos los distingue solo).
///
/// La flecha en vuelo ([flyingArrow]) se dibuja en un overlay 3D encima de las
/// caras ([CubeFlightPainter]) para que pueda salir del cubo hacia el horizonte.
class CubeGameView extends StatelessWidget {
  final SurfaceBoard board;
  final double rotX;
  final double rotY;
  final double zoom;
  final ArrowId? blockedArrowId;
  final CubeArrow? flyingArrow;
  final double flightProgress;
  final void Function(FaceCoord cell) onTapCell;
  final void Function(Offset delta) onPanRotate;

  const CubeGameView({
    super.key,
    required this.board,
    required this.rotX,
    required this.rotY,
    required this.onTapCell,
    required this.onPanRotate,
    this.zoom = 1.0,
    this.blockedArrowId,
    this.flyingArrow,
    this.flightProgress = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) => onPanRotate(details.delta),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final base =
              math.min(constraints.maxWidth, constraints.maxHeight) * 0.4;
          final size = base * zoom;
          final flying = flyingArrow;
          return CubeView(
            size: size,
            rotX: rotX,
            rotY: rotY,
            includeBottom: true, // las 6 caras son jugables
            faceBuilder: (face) => _CubeGameFace(
              face: face,
              board: board,
              blockedArrowId: blockedArrowId,
              frontFacing: CubeGeometry.worldNormalZ(face, rotX, rotY),
              onTapCell: onTapCell,
            ),
            foreground: flying == null
                ? null
                : IgnorePointer(
                    child: CustomPaint(
                      size: Size(size * 2, size * 2),
                      painter: CubeFlightPainter(
                        size: size,
                        rotX: rotX,
                        rotY: rotY,
                        n: board.n,
                        arrow: flying,
                        progress: flightProgress,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _CubeGameFace extends StatelessWidget {
  final CubeFace face;
  final SurfaceBoard board;
  final ArrowId? blockedArrowId;
  final double frontFacing;
  final void Function(FaceCoord cell) onTapCell;

  const _CubeGameFace({
    required this.face,
    required this.board,
    required this.blockedArrowId,
    required this.frontFacing,
    required this.onTapCell,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final n = board.n;
            final col = (details.localPosition.dx / size.width * n)
                .floor()
                .clamp(0, n - 1);
            final row = (details.localPosition.dy / size.height * n)
                .floor()
                .clamp(0, n - 1);
            onTapCell(FaceCoord(face, row, col));
          },
          child: CustomPaint(
            size: size,
            painter: CubeFacePainter(
              face: face,
              board: board,
              blockedArrowId: blockedArrowId,
              frontFacing: frontFacing,
            ),
          ),
        );
      },
    );
  }
}
