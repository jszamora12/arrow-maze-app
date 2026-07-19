import '../../domain/entities/level.dart';
import '../../domain/ports/i_level_repository.dart';
import '../../domain/value_objects/level_id.dart';
import '../mappers/level_mapper.dart';
import '../models/level_data.dart';
import 'data_sources.dart';

/// Implementación offline-first de [ILevelRepository]: intenta refrescar el
/// catálogo desde el backend y, si falla o llega vacío, sirve la caché local
/// (sembrada desde assets en el arranque — jugar nunca depende de la red).
class LevelRepositoryImpl implements ILevelRepository {
  final ILevelRemoteDataSource _remote;
  final ILevelLocalDataSource _local;

  LevelRepositoryImpl(this._remote, this._local);

  Future<List<LevelData>> _catalog() async {
    final cached = await _local.readLevels();
    try {
      final fresh = await _remote.fetchLevels();
      if (fresh.isNotEmpty) {
        // El backend es la fuente de verdad de los niveles planos (2D). Pero los
        // niveles de cubo (3D) son contenido empaquetado con la app que el
        // catálogo remoto no sirve: se conservan de la caché local en lugar de
        // borrarlos al refrescar, para que el modo Cubo no dependa de la DB.
        final freshIds = fresh.map((l) => l.id).toSet();
        final bundledOnly =
            cached.where((l) => !freshIds.contains(l.id)).toList();
        final merged = [...fresh, ...bundledOnly];
        await _local.saveLevels(merged);
        return merged;
      }
    } catch (_) {
      // Sin conexión o backend caído: se sirve la caché sin propagar el error.
    }
    return cached;
  }

  @override
  Future<List<Level>> getAll() async {
    final levels = (await _catalog()).map(LevelMapper.toDomain).toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    return levels;
  }

  @override
  Future<Level?> getById(LevelId id) async {
    final data = await _find(id);
    return data != null ? LevelMapper.toDomain(data) : null;
  }

  @override
  Future<String> getLayoutJson(LevelId id) async {
    final data = await _find(id);
    if (data == null) {
      throw StateError('No hay layout para el nivel $id');
    }
    return data.layoutJson;
  }

  Future<LevelData?> _find(LevelId id) async {
    final catalog = await _catalog();
    for (final level in catalog) {
      if (level.id == id.value) return level;
    }
    return null;
  }
}
