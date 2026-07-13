import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../adapters/repositories/data_sources.dart';
import '../../adapters/repositories/level_repository_impl.dart';
import '../../adapters/repositories/player_repository_impl.dart';
import '../../adapters/facades/game_service_facade.dart';
import '../../adapters/repositories/score_repository_impl.dart';
import '../../application/decorators/exception_handling_use_case_decorator.dart';
import '../../application/decorators/logging_use_case_decorator.dart';
import '../../application/ports/i_logger.dart';
import '../../application/ports/i_session_provider.dart';
import '../../application/commands/fire_arrow_command.dart';
import '../../application/commands/rotate_arrow_command.dart';
import '../../application/use_cases/base_use_case.dart';
import '../../application/use_cases/fire_arrow_use_case.dart';
import '../../application/use_cases/load_level_use_case.dart';
import '../../application/use_cases/load_levels_use_case.dart';
import '../../application/use_cases/rotate_arrow_use_case.dart';
import '../../application/use_cases/submit_score_use_case.dart';
import '../../application/use_cases/sync_progress_use_case.dart';
import '../../application/use_cases/use_case.dart';
import '../../domain/builders/board_from_json_director.dart';
import '../../domain/builders/json_board_builder.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/factories/cell_factory.dart';
import '../../domain/ports/i_level_repository.dart';
import '../../domain/ports/i_player_repository.dart';
import '../../domain/ports/i_score_repository.dart';
import '../../domain/services/scoring_service.dart';
import '../../domain/services/scoring_strategy.dart';
import '../../domain/states/game_state.dart';
import '../../domain/value_objects/firing.dart';
import '../../domain/value_objects/level_id.dart';
import '../local/level_dao.dart';
import '../local/player_dao.dart';
import '../local/score_dao.dart';
import '../local/session_dao.dart';
import '../local/settings_dao.dart';
import '../logging/print_logger.dart';
import '../remote/api_client.dart';
import '../remote/auth_remote_gateway.dart';
import '../remote/level_remote_gateway.dart';
import '../remote/player_remote_gateway.dart';
import '../remote/score_remote_gateway.dart';

/// Localizador de servicios de la app (get_it).
final GetIt getIt = GetIt.instance;

/// URL del backend; se sobreescribe con
/// `--dart-define=API_BASE_URL=https://...` en builds reales.
const String _defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

/// Composition Root de la app (van Deursen & Seemann, cap. 4): único lugar
/// que conoce todas las capas y decide qué implementación satisface cada
/// puerto. Aquí también se apilan los decoradores AOP sobre los casos de uso.
Future<void> initDependencies({String apiBaseUrl = _defaultApiBaseUrl}) async {
  await Hive.initFlutter();
  final levelBox = await Hive.openBox<dynamic>(LevelDao.boxName);
  final progressBox = await Hive.openBox<dynamic>(PlayerDao.boxName);
  final scoreBox = await Hive.openBox<dynamic>(ScoreDao.boxName);
  final sessionBox = await Hive.openBox<dynamic>(SessionDao.boxName);
  final settingsBox = await Hive.openBox<dynamic>(SettingsDao.boxName);

  registerDependencies(
    getIt,
    apiBaseUrl: apiBaseUrl,
    levelBox: levelBox,
    progressBox: progressBox,
    scoreBox: scoreBox,
    sessionBox: sessionBox,
    settingsBox: settingsBox,
  );
}

/// Registro puro (sin IO): separado de [initDependencies] para poder armar el
/// grafo completo en tests con cajas Hive temporales.
void registerDependencies(
  GetIt container, {
  required String apiBaseUrl,
  required Box<dynamic> levelBox,
  required Box<dynamic> progressBox,
  required Box<dynamic> scoreBox,
  required Box<dynamic> sessionBox,
  required Box<dynamic> settingsBox,
}) {
  // --- Framework: sesión, logging, HTTP, DAOs ---
  final sessionDao = SessionDao(sessionBox);
  container
    ..registerLazySingleton<SettingsDao>(() => SettingsDao(settingsBox))
    ..registerLazySingleton<ISessionProvider>(() => sessionDao)
    ..registerLazySingleton<ISessionStorage>(() => sessionDao)
    ..registerLazySingleton<ILogger>(PrintLogger.new)
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        Dio(BaseOptions(baseUrl: apiBaseUrl)),
        tokenProvider: () => container<ISessionProvider>().authToken(),
      ),
    )
    ..registerLazySingleton<ILevelRemoteDataSource>(
      () => LevelRemoteGateway(container<ApiClient>()),
    )
    ..registerLazySingleton<IScoreRemoteDataSource>(
      () => ScoreRemoteGateway(container<ApiClient>()),
    )
    ..registerLazySingleton<AuthRemoteGateway>(
      () => AuthRemoteGateway(container<ApiClient>()),
    )
    ..registerLazySingleton<PlayerRemoteGateway>(
      () => PlayerRemoteGateway(container<ApiClient>()),
    )
    ..registerLazySingleton<ILevelLocalDataSource>(() => LevelDao(levelBox))
    ..registerLazySingleton<IProgressLocalDataSource>(
      () => PlayerDao(progressBox),
    )
    ..registerLazySingleton<IScoreLocalDataSource>(() => ScoreDao(scoreBox));

  // --- Adapters: repositorios que implementan los puertos del dominio ---
  container
    ..registerLazySingleton<ILevelRepository>(
      () => LevelRepositoryImpl(
        container<ILevelRemoteDataSource>(),
        container<ILevelLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<IPlayerRepository>(
      () => PlayerRepositoryImpl(container<IProgressLocalDataSource>()),
    )
    ..registerLazySingleton<IScoreRepository>(
      () => ScoreRepositoryImpl(
        container<IScoreLocalDataSource>(),
        container<IScoreRemoteDataSource>(),
        container<ISessionProvider>(),
      ),
    );

  // --- Dominio: servicios puros y construcción de tableros ---
  container
    ..registerLazySingleton<ScoringService>(
      () => ScoringService(const MovesAndTimeScoringStrategy()),
    )
    ..registerFactory<BoardFromJsonDirector>(
      () => BoardFromJsonDirector(JsonBoardBuilder(const CellFactoryProvider())),
    );

  // --- Aplicación: casos de uso envueltos por los decoradores AOP ---
  // Pila estándar: Logging(ExceptionHandling(caso de uso)). La autorización
  // (AuthorizedUseCaseDecorator) se reserva para acciones que exigen sesión;
  // jugar y guardar progreso local funcionan sin cuenta (offline-first).
  UseCase<I, O> aop<I, O>(UseCase<I, O> useCase, String name) =>
      LoggingUseCaseDecorator(
        ExceptionHandlingUseCaseDecorator(useCase),
        container<ILogger>(),
        name: name,
      );

  container
    ..registerLazySingleton<UseCase<NoParams, List<UnlockableLevel>>>(
      () => aop(
        LoadLevelsUseCase(
          container<ILevelRepository>(),
          container<IPlayerRepository>(),
        ),
        'LoadLevels',
      ),
    )
    ..registerLazySingleton<UseCase<LevelId, GameSession>>(
      () => aop(
        LoadLevelUseCase(
          container<ILevelRepository>(),
          container<BoardFromJsonDirector>(),
        ),
        'LoadLevel',
      ),
    )
    ..registerLazySingleton<UseCase<FireArrowCommand, FireResult>>(
      () => aop(FireArrowUseCase(container<ScoringService>()), 'FireArrow'),
    )
    ..registerLazySingleton<UseCase<RotateArrowCommand, GameState>>(
      () => aop(RotateArrowUseCase(), 'RotateArrow'),
    )
    ..registerLazySingleton<UseCase<SubmitScoreInput, void>>(
      () => aop(
        SubmitScoreUseCase(
          container<IScoreRepository>(),
          container<IPlayerRepository>(),
        ),
        'SubmitScore',
      ),
    )
    ..registerLazySingleton<UseCase<NoParams, void>>(
      () => aop(
        SyncProgressUseCase(
          container<IPlayerRepository>(),
          container<IScoreRepository>(),
          container<IProgressLocalDataSource>(),
          container<IScoreLocalDataSource>(),
          container<PlayerRemoteGateway>(),
        ),
        'SyncProgress',
      ),
    );

  // --- Adapters: fachada del juego para el GameViewModel (GoF Facade) ---
  container.registerLazySingleton<GameServiceFacade>(
    () => GameServiceFacade(
      loadLevel: container(),
      fireArrow: container(),
      rotateArrow: container(),
      submitScore: container(),
    ),
  );
}
