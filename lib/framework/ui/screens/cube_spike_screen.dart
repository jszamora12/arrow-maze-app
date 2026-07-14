import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../widgets/cube/cube_geometry.dart';
import '../widgets/cube/cube_view.dart';

/// **Fase 0 — spike de render.** Valida que podemos dibujar un cubo 3D real,
/// rotarlo con el dedo, ocultar las caras traseras (culling) y componerlas en
/// orden (depth-sort), todo con Flutter nativo y sin motor externo. No hay
/// gameplay: cada cara es un panel de color con rejilla, solo para comprobar
/// que la rotación se ve correcta antes de montar el tablero encima (Fase 2).
class CubeSpikeScreen extends StatefulWidget {
  const CubeSpikeScreen({super.key});

  @override
  State<CubeSpikeScreen> createState() => _CubeSpikeScreenState();
}

class _CubeSpikeScreenState extends State<CubeSpikeScreen> {
  static const _initialRotX = -0.5;
  static const _initialRotY = 0.6;

  double _rotX = _initialRotX;
  double _rotY = _initialRotY;

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotY += details.delta.dx * 0.01;
      _rotX -= details.delta.dy * 0.01;
    });
  }

  void _reset() => setState(() {
        _rotX = _initialRotX;
        _rotY = _initialRotY;
      });

  @override
  Widget build(BuildContext context) {
    final visible = CubeGeometry.visibleFaces(_rotX, _rotY)
        .map((f) => f.name)
        .join(' · ');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cube spike (F0)'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        actions: [
          IconButton(
            tooltip: 'Reset',
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: _onPanUpdate,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size =
                      math.min(constraints.maxWidth, constraints.maxHeight) *
                          0.42;
                  return CubeView(
                    size: size,
                    rotX: _rotX,
                    rotY: _rotY,
                    faceBuilder: (face) => _DemoFace(face: face),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Arrastra para rotar · caras visibles: $visible',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppTextSizes.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cara de demostración: panel de color translúcido con rejilla y etiqueta.
class _DemoFace extends StatelessWidget {
  final CubeFace face;
  const _DemoFace({required this.face});

  static const _labels = {
    CubeFace.front: 'FRONT',
    CubeFace.back: 'BACK',
    CubeFace.right: 'RIGHT',
    CubeFace.left: 'LEFT',
    CubeFace.top: 'TOP',
    CubeFace.bottom: 'BOTTOM',
  };

  Color get _color => switch (face) {
        CubeFace.front => AppColors.arrowPalette[3], // cian
        CubeFace.back => AppColors.arrowPalette[2], // rosa
        CubeFace.right => AppColors.arrowPalette[5], // naranja
        CubeFace.left => AppColors.arrowPalette[0], // verde
        CubeFace.top => AppColors.arrowPalette[4], // púrpura
        CubeFace.bottom => AppColors.arrowPalette[6], // rojo
      };

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color, width: 2),
      ),
      child: CustomPaint(
        painter: _GridPainter(color.withValues(alpha: 0.3)),
        child: Center(
          child: Text(
            _labels[face]!,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
              fontFamily: AppFonts.display,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  const _GridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const n = 5;
    for (var i = 1; i < n; i++) {
      final dx = size.width * i / n;
      final dy = size.height * i / n;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}
