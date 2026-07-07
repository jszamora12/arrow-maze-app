import 'direction.dart';

/// Coordenada espacial de una celda dentro del diseño de un nivel.
///
/// Aunque el tablero se recorre como un grafo dirigido (la adyacencia vive en
/// las aristas), cada nodo conserva una [Position] para que los niveles con
/// forma de cuadrícula puedan diseñarse visualmente y para que un constructor
/// de niveles pueda inferir aristas a partir de posiciones. El grafo sigue
/// siendo la fuente de verdad para el recorrido; este Objeto de Valor es solo
/// una referencia de diseño.
///
/// Inmutable y comparado por valor. El eje `z` está ausente intencionalmente
/// por ahora, pero el modelo de grafo ya soporta topología arbitraria, dejando
/// la extensión 3D como mejora futura sin tocar el recorrido.
class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  /// Posición vecina en la cuadrícula un paso hacia [direction], asumiendo la
  /// orientación de pantalla convencional (la fila crece hacia abajo).
  Position step(Direction direction) {
    switch (direction) {
      case Direction.up:
        return Position(row - 1, col);
      case Direction.down:
        return Position(row + 1, col);
      case Direction.left:
        return Position(row, col - 1);
      case Direction.right:
        return Position(row, col + 1);
    }
  }

  /// Posición resultante de trasladarse [steps] celdas hacia [direction]
  /// (traslación rígida del disparo de una flecha).
  Position translated(Direction direction, int steps) {
    switch (direction) {
      case Direction.up:
        return Position(row - steps, col);
      case Direction.down:
        return Position(row + steps, col);
      case Direction.left:
        return Position(row, col - steps);
      case Direction.right:
        return Position(row, col + steps);
    }
  }

  /// Si [other] es vecina ortogonal inmediata (contigüidad del cuerpo de una flecha).
  bool isAdjacentTo(Position other) =>
      (row - other.row).abs() + (col - other.col).abs() == 1;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Position($row, $col)';
}
