import '../entities/level.dart';
import '../value_objects/level_id.dart';

/// Puerto para cargar definiciones de niveles.
///
/// El dominio y los casos de uso dependen de esta abstracción (principio DIP);
/// los adaptadores concretos (JSON/Hive local, API remota) viven en capas
/// externas y se inyectan. Devolver `Future`s mantiene el puerto agnóstico
/// respecto a si la fuente es local o remota.
abstract interface class ILevelRepository {
  /// Todos los niveles, ordenados por su número de progresión.
  Future<List<Level>> getAll();

  /// Un nivel por id, o `null` si no existe.
  Future<Level?> getById(LevelId id);

  /// El JSON de layout del tablero del nivel [id], usado por el caso de uso
  /// LoadLevel para construir el [Board] mediante el Builder/Director del dominio.
  /// El grafo del tablero se sirve como JSON (desde el backend o el caché local),
  /// separado de la metadata del nivel que devuelve [getById].
  Future<String> getLayoutJson(LevelId id);
}
