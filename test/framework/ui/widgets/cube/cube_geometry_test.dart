import 'dart:math' as math;

import 'package:arrow_maze_app/framework/ui/widgets/cube/cube_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 0 — pruebas de la matemática pura del cubo: culling (qué cara mira a la
/// cámara) y depth-sort (en qué orden pintarlas). Es la parte del spike que
/// sobrevive a la Fase 2, así que se prueba de verdad.
void main() {
  group('CubeGeometry.worldNormalZ', () {
    test('should_face_camera_when_front_and_no_rotation', () {
      expect(CubeGeometry.worldNormalZ(CubeFace.front, 0, 0), closeTo(1, 1e-9));
    });

    test('should_point_away_when_back_and_no_rotation', () {
      expect(CubeGeometry.worldNormalZ(CubeFace.back, 0, 0), closeTo(-1, 1e-9));
    });

    test('should_reveal_left_face_when_rotated_quarter_turn_on_y', () {
      // Girar +90° en Y trae la cara izquierda hacia la cámara y aleja la derecha.
      expect(CubeGeometry.worldNormalZ(CubeFace.left, 0, math.pi / 2),
          greaterThan(0));
      expect(CubeGeometry.worldNormalZ(CubeFace.right, 0, math.pi / 2),
          lessThan(0));
    });
  });

  group('CubeGeometry.visibleFaces', () {
    test('should_show_only_front_when_no_rotation', () {
      expect(CubeGeometry.visibleFaces(0, 0), [CubeFace.front]);
    });

    test('should_never_include_bottom_by_default', () {
      // Con la cara inferior mirando a la cámara, sigue excluida por defecto…
      expect(
        CubeGeometry.visibleFaces(math.pi / 2, 0),
        isNot(contains(CubeFace.bottom)),
      );
      // …y aparece solo si se pide explícitamente.
      expect(
        CubeGeometry.visibleFaces(math.pi / 2, 0, includeBottom: true),
        contains(CubeFace.bottom),
      );
    });

    test('should_sort_from_farthest_to_nearest', () {
      // En una vista 3/4 se ven varias caras; deben venir ordenadas de lejana
      // (menor z) a cercana (mayor z) para pintarlas en el orden correcto.
      final faces = CubeGeometry.visibleFaces(-0.5, 0.6);
      expect(faces.length, greaterThan(1));
      for (var i = 0; i < faces.length - 1; i++) {
        final a = CubeGeometry.worldNormalZ(faces[i], -0.5, 0.6);
        final b = CubeGeometry.worldNormalZ(faces[i + 1], -0.5, 0.6);
        expect(a, lessThanOrEqualTo(b));
      }
    });

    test('should_show_at_most_three_faces_of_an_opaque_cube', () {
      // Un cubo opaco nunca muestra más de tres caras a la vez.
      for (final rx in [-0.8, -0.3, 0.0, 0.4, 0.9]) {
        for (final ry in [-1.2, -0.4, 0.3, 1.0, 2.5]) {
          expect(CubeGeometry.visibleFaces(rx, ry).length,
              lessThanOrEqualTo(3));
        }
      }
    });
  });
}
