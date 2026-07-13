import '../../domain/value_objects/score.dart';
import '../models/score_data.dart';

/// Traduce entre [ScoreData] (persistencia/HTTP) y el VO de dominio [Score].
class ScoreMapper {
  static Score toDomain(ScoreData data) => Score(
        points: data.points,
        moves: data.moves,
        time: Duration(seconds: data.timeSeconds),
        username: data.username,
      );

  static ScoreData toData(Score score) => ScoreData(
        points: score.points,
        moves: score.moves,
        timeSeconds: score.time.inSeconds,
        username: score.username,
      );
}
