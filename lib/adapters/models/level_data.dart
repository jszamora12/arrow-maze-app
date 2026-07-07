/// Datos crudos de un nivel tal como viajan entre gateways, caché local y
/// repositorios (espejo del contrato HTTP del backend). La conversión a la
/// entidad de dominio [Level] es responsabilidad exclusiva del LevelMapper.
class LevelData {
  final String id;
  final int number;
  final String difficulty;
  final String layoutJson;
  final int parMoves;
  final int? timeLimitSeconds;

  const LevelData({
    required this.id,
    required this.number,
    required this.difficulty,
    required this.layoutJson,
    required this.parMoves,
    this.timeLimitSeconds,
  });

  factory LevelData.fromJson(Map<String, dynamic> json) => LevelData(
        id: json['id'] as String,
        number: json['number'] as int,
        difficulty: json['difficulty'] as String,
        layoutJson: json['layoutJson'] as String,
        parMoves: json['parMoves'] as int,
        timeLimitSeconds: json['timeLimit'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'difficulty': difficulty,
        'layoutJson': layoutJson,
        'parMoves': parMoves,
        'timeLimit': timeLimitSeconds,
      };
}
