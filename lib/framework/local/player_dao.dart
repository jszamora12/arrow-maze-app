import 'package:hive/hive.dart';

import '../../adapters/repositories/data_sources.dart';

/// DAO Hive del progreso del jugador: ids de niveles completados.
class PlayerDao implements IProgressLocalDataSource {
  static const boxName = 'progress';
  static const _completedKey = 'completed';

  final Box<dynamic> _box;

  PlayerDao(this._box);

  @override
  Future<Set<String>> readCompletedLevelIds() async {
    final raw = _box.get(_completedKey) as List?;
    return raw?.cast<String>().toSet() ?? {};
  }

  @override
  Future<void> addCompletedLevelId(String levelId) async {
    final current = await readCompletedLevelIds();
    await _box.put(_completedKey, {...current, levelId}.toList());
  }
}
