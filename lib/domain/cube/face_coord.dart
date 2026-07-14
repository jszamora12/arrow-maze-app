import 'cube_face.dart';

/// Coordenada de una celda sobre la superficie del cubo: en qué [face] está y
/// su posición `(row, col)` dentro de esa cara (fila crece hacia abajo, columna
/// hacia la derecha — misma convención que el tablero 2D).
///
/// Es un Objeto de Valor inmutable, comparado por valor. Es el análogo 3D de
/// [Position]: donde el tablero plano usaba `(row, col)` global, la superficie
/// del cubo usa `(face, row, col)` porque la misma `(row, col)` existe en las
/// seis caras. La continuidad entre caras (qué hay "más allá" de un borde) la
/// resuelve [CubeSurface], no esta clase.
class FaceCoord {
  final CubeFace face;
  final int row;
  final int col;

  const FaceCoord(this.face, this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FaceCoord &&
          other.face == face &&
          other.row == row &&
          other.col == col;

  @override
  int get hashCode => Object.hash(face, row, col);

  @override
  String toString() => 'FaceCoord(${face.name}, $row, $col)';
}
