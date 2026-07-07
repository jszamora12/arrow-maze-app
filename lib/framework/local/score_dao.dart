import 'package:hive/hive.dart';

import '../../adapters/models/score_data.dart';
import '../../adapters/repositories/data_sources.dart';

/// DAO Hive para puntuaciones locales: una lista de mapas por nivel
/// (clave = levelId). Implementa el contrato definido en la capa Adapters.
class ScoreDao implements IScoreLocalDataSource {
  static const boxName = 'scores';

  final Box<dynamic> _box;

  ScoreDao(this._box);

  @override
  Future<void> saveScore(String levelId, ScoreData score) async {
    final current = await readScores(levelId);
    final updated = [...current, score].map((s) => s.toJson()).toList();
    await _box.put(levelId, updated);
  }

  @override
  Future<List<ScoreData>> readScores(String levelId) async {
    final raw = _box.get(levelId) as List?;
    if (raw == null) return [];
    return raw
        .map((e) => ScoreData.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
