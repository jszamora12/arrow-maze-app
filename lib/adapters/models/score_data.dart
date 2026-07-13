class ScoreData {
  final int points;
  final int moves;
  final int timeSeconds;
  final String? username;

  const ScoreData({
    required this.points,
    required this.moves,
    required this.timeSeconds,
    this.username,
  });

  factory ScoreData.fromJson(Map<String, dynamic> json) => ScoreData(
        points: json['points'] as int,
        moves: json['moves'] as int? ?? 0,
        timeSeconds: json['time'] as int? ?? 0,
        username: json['username'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'points': points,
        'moves': moves,
        'time': timeSeconds,
        'username': username,
      };
}
