/// Resultado de puntuar un nivel completado.
///
/// Objeto de Valor inmutable que registra los [points] obtenidos junto con los
/// insumos que los produjeron ([moves] y [time]) para que el desglose sea
/// transparente y el mismo VO pueda alimentar el leaderboard. El ordenamiento
/// es descendente por puntos (el orden natural del ranking), expuesto mediante
/// [Comparable].
class Score implements Comparable<Score> {
  final int points;
  final int moves;
  final Duration time;
  final String? username;

  const Score({
    required this.points,
    required this.moves,
    required this.time,
    this.username,
  });

  /// Más puntos primero; empates resueltos por menos movimientos, luego menos tiempo.
  @override
  int compareTo(Score other) {
    if (points != other.points) return other.points.compareTo(points);
    if (moves != other.moves) return moves.compareTo(other.moves);
    return time.compareTo(other.time);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Score &&
          other.points == points &&
          other.moves == moves &&
          other.time == time &&
          other.username == username;

  @override
  int get hashCode => Object.hash(points, moves, time, username);

  @override
  String toString() =>
      'Score(puntos: $points, movimientos: $moves, tiempo: ${time.inSeconds}s, username: $username)';
}
