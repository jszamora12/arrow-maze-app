/// Contratos entre los repositorios (capa Adapters) y las fuentes de datos
/// concretas (capa Framework: gateways Dio y DAOs Hive).
///
/// Los repositorios dependen de estas abstracciones y no de Dio/Hive (DIP);
/// la capa Framework las implementa (Clean Mobile Architecture, Efthymiou:
/// los detalles de IO viven en el anillo más externo).
library;

import '../models/level_data.dart';
import '../models/score_data.dart';

/// Fuente remota del catálogo de niveles (API del backend).
abstract interface class ILevelRemoteDataSource {
  Future<List<LevelData>> fetchLevels();
}

/// Caché local del catálogo de niveles (para jugar sin conexión).
///
/// La versión de formato permite invalidar la caché cuando el esquema del
/// layout cambia entre versiones de la app (la siembra desde assets vuelve
/// a ejecutarse en vez de servir JSON incompatible).
abstract interface class ILevelLocalDataSource {
  Future<List<LevelData>> readLevels();
  Future<void> saveLevels(List<LevelData> levels);
  Future<int> readCatalogVersion();
  Future<void> saveCatalogVersion(int version);
}

/// Progreso local del jugador: niveles completados.
abstract interface class IProgressLocalDataSource {
  Future<Set<String>> readCompletedLevelIds();
  Future<void> addCompletedLevelId(String levelId);
}

/// Envío de puntuaciones y lectura de leaderboards remotos.
abstract interface class IScoreRemoteDataSource {
  Future<void> submitScore({
    required String recordId,
    required String levelId,
    required ScoreData score,
  });

  Future<List<ScoreData>> fetchLevelLeaderboard(String levelId, {int limit});
}

/// Puntuaciones locales por nivel (historial propio del dispositivo).
abstract interface class IScoreLocalDataSource {
  Future<void> saveScore(String levelId, ScoreData score);
  Future<List<ScoreData>> readScores(String levelId);
}

/// Escritura de la sesión de usuario (el puerto de lectura es ISessionProvider,
/// en la capa de aplicación; esta interfaz añade lo que solo la capa de datos
/// necesita: guardar y borrar el token tras login/logout).
abstract interface class ISessionStorage {
  Future<void> saveToken(String token);
  Future<void> clearToken();
}
