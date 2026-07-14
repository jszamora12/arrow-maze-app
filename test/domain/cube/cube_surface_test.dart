import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/cube_surface.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 1A — la topología de la superficie es la parte más delicada del cubo,
/// así que se prueba con invariantes fuertes (no solo casos puntuales):
/// reversibilidad de cada cruce de costura y cierre al dar la vuelta al cubo.
void main() {
  const n = 5;
  const surface = CubeSurface(n);

  group('paso dentro de una cara', () {
    test('should_stay_on_face_when_move_is_interior', () {
      expect(
        surface.step(const FaceCoord(CubeFace.front, 2, 2), Direction.right),
        const SurfaceStep(FaceCoord(CubeFace.front, 2, 3), Direction.right),
      );
      expect(
        surface.step(const FaceCoord(CubeFace.front, 2, 2), Direction.up),
        const SurfaceStep(FaceCoord(CubeFace.front, 1, 2), Direction.up),
      );
    });
  });

  group('cruce de costura', () {
    test('should_cross_to_right_face_keeping_row_when_leaving_front_right', () {
      // Salir por el borde derecho de FRONT entra por el borde izquierdo de
      // RIGHT, conservando la fila y el rumbo (ambas caras "bajan" en -y).
      expect(
        surface.step(const FaceCoord(CubeFace.front, 1, 4), Direction.right),
        const SurfaceStep(FaceCoord(CubeFace.right, 1, 0), Direction.right),
      );
    });

    test('should_land_on_valid_cell_for_every_edge_crossing', () {
      // Ningún cruce puede caer fuera de rango.
      for (final face in CubeFace.values) {
        for (final dir in Direction.values) {
          // Una celda pegada al borde por el que se sale en ese rumbo.
          final edge = switch (dir) {
            Direction.up => FaceCoord(face, 0, 2),
            Direction.down => FaceCoord(face, n - 1, 2),
            Direction.left => FaceCoord(face, 2, 0),
            Direction.right => FaceCoord(face, 2, n - 1),
          };
          final s = surface.step(edge, dir);
          expect(s.coord.face, isNot(face),
              reason: 'salir de $edge hacia ${dir.name} debe cambiar de cara');
          expect(surface.inBounds(s.coord.row, s.coord.col), isTrue,
              reason: 'cruce desde $edge hacia ${dir.name} cayó fuera: ${s.coord}');
        }
      }
    });

    test('should_be_reversible_for_every_edge_crossing', () {
      // Cruzar una costura y desandar el paso (rumbo opuesto) devuelve a la
      // celda original con el rumbo original invertido.
      for (final face in CubeFace.values) {
        for (final dir in Direction.values) {
          final edge = switch (dir) {
            Direction.up => FaceCoord(face, 0, 2),
            Direction.down => FaceCoord(face, n - 1, 2),
            Direction.left => FaceCoord(face, 2, 0),
            Direction.right => FaceCoord(face, 2, n - 1),
          };
          final crossed = surface.step(edge, dir);
          final back = surface.step(crossed.coord, crossed.heading.opposite);
          expect(back, SurfaceStep(edge, dir.opposite),
              reason: 'no reversible desde $edge hacia ${dir.name}');
        }
      }
    });
  });

  group('cierre de vuelta', () {
    test('should_return_to_start_after_walking_the_equator', () {
      // Ecuador horizontal: front → right → back → left → front.
      var pos = const FaceCoord(CubeFace.front, 0, 0);
      var dir = Direction.right;
      for (var i = 0; i < 4 * n; i++) {
        final s = surface.step(pos, dir);
        pos = s.coord;
        dir = s.heading;
      }
      expect(pos, const FaceCoord(CubeFace.front, 0, 0));
      expect(dir, Direction.right);
    });

    test('should_return_to_start_after_walking_a_vertical_loop', () {
      // Meridiano vertical: front → top → back → bottom → front.
      var pos = const FaceCoord(CubeFace.front, 0, 2);
      var dir = Direction.up;
      for (var i = 0; i < 4 * n; i++) {
        final s = surface.step(pos, dir);
        pos = s.coord;
        dir = s.heading;
      }
      expect(pos, const FaceCoord(CubeFace.front, 0, 2));
    });

    test('should_close_loops_for_any_face_size', () {
      for (final size in [3, 4, 6, 8]) {
        final s = CubeSurface(size);
        var pos = const FaceCoord(CubeFace.top, 0, 0);
        var dir = Direction.right;
        for (var i = 0; i < 4 * size; i++) {
          final step = s.step(pos, dir);
          pos = step.coord;
          dir = step.heading;
        }
        expect(pos, const FaceCoord(CubeFace.top, 0, 0),
            reason: 'no cerró la vuelta con n=$size');
      }
    });
  });
}
