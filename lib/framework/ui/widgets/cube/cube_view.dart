import 'package:flutter/material.dart';

import 'cube_geometry.dart';

/// Renderiza un cubo 3D rotable componiendo seis caras-widget con [Transform]
/// (perspectiva + rotación por [Matrix4]), aplicando backface culling y
/// depth-sort manual vía [CubeGeometry].
///
/// Es agnóstico a QUÉ hay en cada cara: [faceBuilder] decide el contenido. En
/// la Fase 0 son caras de demostración de color; en la Fase 2 será el tablero
/// real de cada cara (reusando el painter 2D). Como cada cara es un widget
/// real, el hit-testing del tap seguirá siendo nativo.
class CubeView extends StatelessWidget {
  /// Longitud de la arista del cubo, en píxeles lógicos.
  final double size;

  /// Rotación global alrededor de los ejes X (cabeceo) e Y (giro), en radianes.
  final double rotX;
  final double rotY;

  /// Fuerza de la perspectiva (entrada [3,2] de la matriz). Negativa: lo cercano
  /// se ve más grande.
  final double perspective;

  /// Si se dibuja también la cara inferior (por defecto no: el juego la ignora).
  final bool includeBottom;

  /// Construye el contenido de cada cara visible.
  final Widget Function(CubeFace face) faceBuilder;

  /// Capa opcional dibujada ENCIMA de las caras, llenando la caja del cubo
  /// (`size × 2`). Sirve para elementos que cruzan caras o salen del cubo, como
  /// la flecha en vuelo, que no deben recortarse por cara.
  final Widget? foreground;

  const CubeView({
    super.key,
    required this.size,
    required this.rotX,
    required this.rotY,
    required this.faceBuilder,
    this.perspective = CubeGeometry.defaultPerspective,
    this.includeBottom = false,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final faces = CubeGeometry.visibleFaces(
      rotX,
      rotY,
      includeBottom: includeBottom,
    );
    return Center(
      child: SizedBox(
        width: size * 2,
        height: size * 2,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final face in faces)
              Transform(
                alignment: Alignment.center,
                transform:
                    CubeGeometry.faceMatrix(face, size, rotX, rotY, perspective),
                child: SizedBox(
                  width: size,
                  height: size,
                  child: faceBuilder(face),
                ),
              ),
            if (foreground != null)
              SizedBox(width: size * 2, height: size * 2, child: foreground),
          ],
        ),
      ),
    );
  }
}
