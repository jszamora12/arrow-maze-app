/// Datos crudos de una puntuación para persistencia local y envío remoto.
class ScoreData {
  final int points;
  final int moves;
  final int timeSeconds;

  const ScoreData({
    required this.points,
    required this.moves,
    required this.timeSeconds,
  });

  factory ScoreData.fromJson(Map<String, dynamic> json) => ScoreData(
        points: json['points'] as int,
        moves: json['moves'] as int,
        timeSeconds: json['time'] as int,
      );

  Map<String, dynamic> toJson() => {
        'points': points,
        'moves': moves,
        'time': timeSeconds,
      };
}
