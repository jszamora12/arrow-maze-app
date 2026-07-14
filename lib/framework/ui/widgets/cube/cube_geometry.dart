import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/cube/cube_face.dart';

// Re-exporta CubeFace para que quienes importan esta librería de render sigan
// viéndolo sin cambiar sus imports (la fuente de verdad vive en el dominio).
export '../../../../domain/cube/cube_face.dart';

/// Matemática pura del cubo 3D: coloca cada cara plana en el espacio, decide
/// cuáles miran a la cámara (backface culling) y en qué orden pintarlas
/// (depth-sort manual, porque Flutter no tiene z-buffer para widgets).
///
/// Marco local: x→derecha, y→abajo (convención de pantalla de Flutter),
/// z→hacia el espectador. La cámara mira desde +z hacia el origen.
///
/// Esta clase es la parte de la Fase 0 que sobrevive al spike: en la Fase 2 el
/// `faceBuilder` del [CubeView] cambiará las caras de demostración por el
/// tablero real de cada cara, pero esta geometría queda intacta.
abstract final class CubeGeometry {
  /// Perspectiva por defecto (entrada [3,2] de la matriz). Compartida por el
  /// render de las caras y el overlay de la flecha en vuelo para que coincidan.
  static const double defaultPerspective = -0.0018;

  /// Normal saliente de cada cara en el marco local del cubo (sin rotar).
  static (double, double, double) localNormal(CubeFace f) => switch (f) {
        CubeFace.front => (0, 0, 1),
        CubeFace.back => (0, 0, -1),
        CubeFace.right => (1, 0, 0),
        CubeFace.left => (-1, 0, 0),
        CubeFace.top => (0, -1, 0),
        CubeFace.bottom => (0, 1, 0),
      };

  /// Orienta una cara plana —que nace mirando +z en el origen— y la empuja a su
  /// lugar en el cubo de arista [size]. (Se encadena traslación y luego
  /// rotación para trasladar en ejes de mundo *después* de orientar la cara.)
  static Matrix4 placement(CubeFace f, double size) {
    final half = size / 2;
    return switch (f) {
      CubeFace.front => Matrix4.translationValues(0, 0, half),
      CubeFace.back => Matrix4.translationValues(0, 0, -half)..rotateY(math.pi),
      CubeFace.right => Matrix4.translationValues(half, 0, 0)
        ..rotateY(math.pi / 2),
      CubeFace.left => Matrix4.translationValues(-half, 0, 0)
        ..rotateY(-math.pi / 2),
      CubeFace.top => Matrix4.translationValues(0, -half, 0)
        ..rotateX(math.pi / 2),
      CubeFace.bottom => Matrix4.translationValues(0, half, 0)
        ..rotateX(-math.pi / 2),
    };
  }

  /// Componente z de la normal de la cara tras la rotación global (Ry y luego
  /// Rx, el mismo orden que aplica [faceMatrix]). `> 0` ⇒ la cara mira hacia la
  /// cámara ⇒ es visible.
  static double worldNormalZ(CubeFace f, double rotX, double rotY) {
    final (nx, ny, nz) = localNormal(f);
    final afterY = -nx * math.sin(rotY) + nz * math.cos(rotY); // Ry
    return ny * math.sin(rotX) + afterY * math.cos(rotX); // Rx
  }

  /// Matriz completa (perspectiva + rotación global + colocación) para el
  /// [Transform] de una cara.
  static Matrix4 faceMatrix(
    CubeFace f,
    double size,
    double rotX,
    double rotY,
    double perspective,
  ) =>
      Matrix4.identity()
        ..setEntry(3, 2, perspective)
        ..rotateX(rotX)
        ..rotateY(rotY)
        ..multiply(placement(f, size));

  /// Caras que miran a la cámara, ordenadas de la más lejana a la más cercana,
  /// para componerlas en el orden correcto sin z-buffer (la cercana se pinta
  /// encima). Excluye `bottom` salvo que [includeBottom] sea `true`.
  static List<CubeFace> visibleFaces(
    double rotX,
    double rotY, {
    bool includeBottom = false,
  }) {
    final faces = <CubeFace>[
      for (final f in CubeFace.values)
        if (includeBottom || f != CubeFace.bottom)
          if (worldNormalZ(f, rotX, rotY) > 0.02) f,
    ];
    faces.sort((a, b) =>
        worldNormalZ(a, rotX, rotY).compareTo(worldNormalZ(b, rotX, rotY)));
    return faces;
  }
}
