import 'package:hive/hive.dart';

import '../../adapters/models/level_data.dart';
import '../../adapters/repositories/data_sources.dart';

/// DAO Hive para la caché del catálogo de niveles (clave única 'catalog').
class LevelDao implements ILevelLocalDataSource {
  static const boxName = 'levels';
  static const _catalogKey = 'catalog';

  final Box<dynamic> _box;

  LevelDao(this._box);

  @override
  Future<List<LevelData>> readLevels() async {
    final raw = _box.get(_catalogKey) as List?;
    if (raw == null) return [];
    return raw
        .map((e) => LevelData.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveLevels(List<LevelData> levels) =>
      _box.put(_catalogKey, levels.map((l) => l.toJson()).toList());
}
