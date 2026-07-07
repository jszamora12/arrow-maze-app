/// Dirección cardinal que puede apuntar una flecha y, equivalentemente,
/// la etiqueta de una arista dirigida en el grafo del tablero.
///
/// Se modela como enum enriquecido para que sea un Objeto de Valor puro e
/// inmutable con comportamiento propio pero sin identidad. La rotación se
/// define aquí (el jugador rota la flecha de una celda) en lugar de dispersar
/// esa lógica en las entidades que contienen una [Direction].
///
/// El orden de declaración codifica el ciclo en sentido horario:
/// arriba → derecha → abajo → izquierda.
enum Direction {
  up('up'),
  right('right'),
  down('down'),
  left('left');

  final String value;
  const Direction(this.value);

  /// Dirección resultante de rotar 90° en sentido horario (un toque del jugador).
  Direction get clockwise =>
      Direction.values[(index + 1) % Direction.values.length];

  /// Dirección resultante de rotar 90° en sentido antihorario.
  Direction get counterClockwise =>
      Direction.values[(index + 3) % Direction.values.length];

  /// Dirección opuesta (180°).
  Direction get opposite =>
      Direction.values[(index + 2) % Direction.values.length];
}
