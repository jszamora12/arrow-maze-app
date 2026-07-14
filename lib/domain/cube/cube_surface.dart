import '../value_objects/direction.dart';
import 'cube_face.dart';
import 'face_coord.dart';

/// Resultado de dar un paso sobre la superficie del cubo: la nueva celda y el
/// nuevo rumbo. El rumbo puede cambiar al cruzar una costura, porque una línea
/// "recta" en 3D se ve doblada cuando el cubo se despliega en una red plana.
class SurfaceStep {
  final FaceCoord coord;
  final Direction heading;

  const SurfaceStep(this.coord, this.heading);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurfaceStep && other.coord == coord && other.heading == heading;

  @override
  int get hashCode => Object.hash(coord, heading);

  @override
  String toString() => 'SurfaceStep($coord, ${heading.name})';
}

/// Marco 3D de una cara: su normal saliente y las direcciones (en el espacio)
/// hacia las que crecen fila y columna. Se cumple `normal = rowAxis × colAxis`.
typedef _Vec3 = (double, double, double);

class _Frame {
  final _Vec3 normal;
  final _Vec3 rowAxis; // dirección 3D de "fila que aumenta" (hacia abajo)
  final _Vec3 colAxis; // dirección 3D de "columna que aumenta" (hacia la derecha)
  const _Frame(this.normal, this.rowAxis, this.colAxis);
}

/// **La topología de la superficie del cubo** (la "tabla de costuras").
///
/// Sabe caminar de una celda a la vecina en un rumbo dado, cruzando de una cara
/// a otra por sus aristas compartidas y reorientando `(fila, col)` y el rumbo al
/// marco de la cara de destino. Es lo que convierte seis rejillas planas en una
/// única superficie continua sobre la que las flechas serpentean.
///
/// **Derivación geométrica (decisión de diseño):** en lugar de escribir a mano
/// las 24 transiciones de arista (6 caras × 4 bordes) — propenso a errores de
/// signo/volteo — cada cara se embebe en un cubo `[-1, 1]³` con su [_Frame], y
/// el cruce se resuelve con geometría: se lleva la celda a su centro 3D, se sale
/// medio paso hasta la arista, se dobla 90° sobre la cara vecina y se vuelve a
/// leer `(fila, col)` en el marco de esa cara. Correcto por construcción y
/// cubierto por tests de invariantes (reversibilidad y cierre de vuelta).
///
/// (Alternativa OCP considerada: una `const` con las 24 entradas explícitas
/// evitaría la trigonometría pero sería más frágil de auditar; se prefirió la
/// derivación por ser autovalidable.)
class CubeSurface {
  /// Celdas por lado de cada cara (la cara es `n × n`).
  final int n;

  const CubeSurface(this.n);

  static const Map<CubeFace, _Frame> _frames = {
    CubeFace.front: _Frame((0, 0, 1), (0, -1, 0), (1, 0, 0)),
    CubeFace.back: _Frame((0, 0, -1), (0, -1, 0), (-1, 0, 0)),
    CubeFace.right: _Frame((1, 0, 0), (0, -1, 0), (0, 0, -1)),
    CubeFace.left: _Frame((-1, 0, 0), (0, -1, 0), (0, 0, 1)),
    CubeFace.top: _Frame((0, 1, 0), (0, 0, 1), (1, 0, 0)),
    CubeFace.bottom: _Frame((0, -1, 0), (0, 0, -1), (1, 0, 0)),
  };

  /// `true` si `(row, col)` cae dentro de una cara.
  bool inBounds(int row, int col) =>
      row >= 0 && row < n && col >= 0 && col < n;

  /// `true` si [b] es vecina inmediata de [a] sobre la superficie (contando los
  /// cruces de costura). Se usa para validar que el cuerpo de una flecha es
  /// contiguo aunque serpentee por varias caras.
  bool areAdjacent(FaceCoord a, FaceCoord b) =>
      Direction.values.any((dir) => step(a, dir).coord == b);

  /// Da un paso desde [from] en el rumbo [heading]. Si el paso sale de la cara,
  /// cruza la costura a la cara vecina y reorienta la celda y el rumbo.
  SurfaceStep step(FaceCoord from, Direction heading) {
    final (dRow, dCol) = _delta(heading);
    final nextRow = from.row + dRow;
    final nextCol = from.col + dCol;

    if (inBounds(nextRow, nextCol)) {
      return SurfaceStep(FaceCoord(from.face, nextRow, nextCol), heading);
    }
    return _crossSeam(from, heading);
  }

  SurfaceStep _crossSeam(FaceCoord from, Direction heading) {
    final f = _frames[from.face]!;
    final step = 1.0 / n; // medio lado de celda en el cubo [-1, 1]

    // Centro 3D de la celda actual.
    final center = _add(
      _add(f.normal, _scaled(f.rowAxis, _u(from.row))),
      _scaled(f.colAxis, _u(from.col)),
    );

    // Medio paso en el rumbo de salida ⇒ punto sobre la arista compartida.
    final exit = _exitAxis(f, heading);
    final onEdge = _add(center, _scaled(exit, step));

    // Al doblar sobre la cara vecina, "adelante" pasa a apuntar hacia dentro
    // del cubo desde la cara actual: el nuevo rumbo 3D es -normal de la cara.
    final newHeading3d = _scaled(f.normal, -1);
    final destCenter = _add(onEdge, _scaled(newHeading3d, step));

    // La cara de destino es aquella cuya normal contiene al punto (dot ≈ 1).
    final destFace = _faceContaining(destCenter);
    final g = _frames[destFace]!;

    final destRow = _index(_dot(destCenter, g.rowAxis));
    final destCol = _index(_dot(destCenter, g.colAxis));
    final destHeading = _headingFrom3d(g, newHeading3d);

    return SurfaceStep(FaceCoord(destFace, destRow, destCol), destHeading);
  }

  // --- Traducciones fila/col ⇄ dirección ---

  static (int, int) _delta(Direction d) => switch (d) {
        Direction.up => (-1, 0),
        Direction.down => (1, 0),
        Direction.left => (0, -1),
        Direction.right => (0, 1),
      };

  /// Eje 3D (con signo) hacia el que se mueve un rumbo dentro de su cara.
  _Vec3 _exitAxis(_Frame f, Direction d) => switch (d) {
        Direction.up => _scaled(f.rowAxis, -1),
        Direction.down => f.rowAxis,
        Direction.left => _scaled(f.colAxis, -1),
        Direction.right => f.colAxis,
      };

  /// Convierte un vector de rumbo 3D (que coincide con ±rowAxis o ±colAxis de la
  /// cara de destino) en su [Direction] local.
  Direction _headingFrom3d(_Frame g, _Vec3 h) {
    if (_dot(h, g.rowAxis) > 0.5) return Direction.down;
    if (_dot(h, g.rowAxis) < -0.5) return Direction.up;
    if (_dot(h, g.colAxis) > 0.5) return Direction.right;
    return Direction.left;
  }

  CubeFace _faceContaining(_Vec3 p) {
    var best = CubeFace.front;
    var bestDot = double.negativeInfinity;
    for (final entry in _frames.entries) {
      final d = _dot(p, entry.value.normal);
      if (d > bestDot) {
        bestDot = d;
        best = entry.key;
      }
    }
    return best;
  }

  /// Posición del índice de fila/col en el cubo `[-1, 1]` (centro de celda).
  double _u(int index) => 2 * (index + 0.5) / n - 1;

  /// Inversa de [_u]: de la posición `[-1, 1]` al índice de celda.
  int _index(double u) => (((u + 1) * n - 1) / 2).round();

  // --- Álgebra vectorial mínima ---

  static _Vec3 _add(_Vec3 a, _Vec3 b) =>
      (a.$1 + b.$1, a.$2 + b.$2, a.$3 + b.$3);

  static _Vec3 _scaled(_Vec3 a, double s) => (a.$1 * s, a.$2 * s, a.$3 * s);

  static double _dot(_Vec3 a, _Vec3 b) =>
      a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;
}
