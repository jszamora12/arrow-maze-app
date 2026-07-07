import 'dart:io';

import 'package:arrow_maze_app/adapters/repositories/data_sources.dart';
import 'package:arrow_maze_app/application/use_cases/base_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/load_levels_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/ports/i_score_repository.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';
import 'package:arrow_maze_app/domain/value_objects/traversal.dart';
import 'package:arrow_maze_app/application/use_cases/check_victory_use_case.dart';
import 'package:arrow_maze_app/application/commands/rotate_cell_command.dart';
import 'package:arrow_maze_app/application/use_cases/submit_score_use_case.dart';
import 'package:arrow_maze_app/domain/states/game_state.dart';
import 'package:arrow_maze_app/framework/di/injection_container.dart';
import 'package:arrow_maze_app/framework/local/asset_level_seeder.dart';
import 'package:arrow_maze_app/framework/local/level_dao.dart';
import 'package:arrow_maze_app/framework/local/player_dao.dart';
import 'package:arrow_maze_app/framework/local/score_dao.dart';
import 'package:arrow_maze_app/framework/local/session_dao.dart';
import 'package:arrow_maze_app/framework/local/settings_dao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

/// Test de integración de la app completa (sin UI): el grafo real de DI con
/// Hive de verdad y los 15 niveles reales, jugando el nivel 1 de punta a
/// punta. El backend no está disponible (puerto muerto): valida además la
/// política offline-first de los repositorios.
void main() {
  late Directory tempDir;
  late GetIt container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('integration');
    Hive.init(tempDir.path);
    container = GetIt.asNewInstance();

    registerDependencies(
      container,
      // Puerto sin servicio: toda llamada remota falla rápido y en silencio.
      apiBaseUrl: 'http://127.0.0.1:65500',
      levelBox: await Hive.openBox<dynamic>(LevelDao.boxName),
      progressBox: await Hive.openBox<dynamic>(PlayerDao.boxName),
      scoreBox: await Hive.openBox<dynamic>(ScoreDao.boxName),
      sessionBox: await Hive.openBox<dynamic>(SessionDao.boxName),
      settingsBox: await Hive.openBox<dynamic>(SettingsDao.boxName),
    );

    // Siembra los mismos assets que usa la app (leídos de disco: aquí no hay
    // rootBundle) a través del contrato real ILevelLocalDataSource.
    final levels = List.generate(AssetLevelSeeder.levelCount, (i) {
      final file = File(
        'assets/levels/level_${(i + 1).toString().padLeft(2, '0')}.json',
      );
      return AssetLevelSeeder.parseAssetLevel(file.readAsStringSync());
    });
    await container<ILevelLocalDataSource>().saveLevels(levels);
  });

  tearDown(() async {
    await container.reset();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  /// Resuelve el nivel como lo haría el jugador: encuentra el camino más
  /// corto hacia la salida y rota cada flecha hasta alinearla con él.
  Future<void> solve(GameSession session) async {
    final board = session.board;

    // BFS de celdas transitables para reconstruir el camino óptimo
    final previous = <CellId, CellId>{};
    final queue = [board.startCellId];
    final visited = <CellId>{board.startCellId};
    CellId? exitId;
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (board.cellById(current).isExit) {
        exitId = current;
        break;
      }
      for (final direction in Direction.values) {
        final next = board.neighbor(current, direction);
        if (next != null && next.isTraversable && visited.add(next.id)) {
          previous[next.id] = current;
          queue.add(next.id);
        }
      }
    }
    expect(exitId, isNotNull, reason: 'el nivel debe ser resoluble');

    final path = <CellId>[exitId!];
    while (path.first != board.startCellId) {
      path.insert(0, previous[path.first]!);
    }

    // Alinear cada flecha del camino con su siguiente paso (rotando de a 90°)
    final rotateCell = container<UseCase<RotateCellCommand, GameState>>();
    for (var i = 0; i < path.length - 1; i++) {
      final cell = board.cellById(path[i]);
      if (cell is! ArrowCell) continue;
      final required = Direction.values.firstWhere(
        (d) => board.neighbor(path[i], d)?.id == path[i + 1],
      );
      while (cell.direction != required) {
        await rotateCell.execute(RotateCellCommand(session, path[i]));
      }
    }
  }

  test(
      'should_unlock_level_2_and_record_score_when_level_1_is_played_end_to_end',
      () async {
    // Arrange: catálogo con solo el nivel 1 desbloqueado
    final loadLevels = container<UseCase<NoParams, List<UnlockableLevel>>>();
    final initial = await loadLevels.execute(const NoParams());
    expect(initial, hasLength(15));
    expect(initial.first.unlocked, isTrue);
    expect(initial.skip(1).any((l) => l.unlocked), isFalse);

    // Act 1: cargar y arrancar el nivel 1
    final session = await container<UseCase<LevelId, GameSession>>()
        .execute(initial.first.level.id);
    session.begin();

    // Act 2: resolver rotando flechas y lanzar el recorrido
    await solve(session);
    final path = await container<UseCase<GameSession, PathResult>>()
        .execute(session);
    expect(path.isVictory, isTrue);

    // Act 3: cerrar la partida y registrar la puntuación
    final score = await container<UseCase<CheckVictoryInput, Score?>>()
        .execute(CheckVictoryInput(session, path));
    expect(score, isNotNull);
    await container<UseCase<SubmitScoreInput, void>>()
        .execute(SubmitScoreInput(session.level.id, score!));

    // Assert: nivel 2 desbloqueado y mejor marca persistida en Hive
    final after = await loadLevels.execute(const NoParams());
    expect(after[0].unlocked, isTrue);
    expect(after[1].unlocked, isTrue);
    expect(after.skip(2).any((l) => l.unlocked), isFalse);

    final best = await container<IScoreRepository>().best(session.level.id);
    expect(best, isNotNull);
    expect(best!.points, score.points);
  });

  test('should_survive_dead_backend_when_loading_catalog', () async {
    // El gateway remoto apunta a un puerto muerto: el catálogo sale del caché
    final levels = await container<UseCase<NoParams, List<UnlockableLevel>>>()
        .execute(const NoParams());

    expect(levels, hasLength(15));
  });
}
