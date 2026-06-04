import '../entities/level.dart';
import '../value_objects/level_id.dart';

/// Port for loading level definitions. The domain and use cases depend on this
/// abstraction (DIP); concrete adapters (local JSON/Hive, remote API) live in
/// outer layers and are injected in. Returning `Future`s keeps it agnostic to
/// whether the source is local or remote.
abstract interface class ILevelRepository {
  /// All levels, ordered by their progression number.
  Future<List<Level>> getAll();

  /// A single level by id, or `null` if it does not exist.
  Future<Level?> getById(LevelId id);
}
