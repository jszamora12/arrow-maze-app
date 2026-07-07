// Fakes y fixtures compartidos para los tests de la capa de aplicación.
// No es un archivo de test (sin main). Usa fakes escritos a mano en lugar de
// mockito: la orquestación de los casos de uso se prueba mejor con dobles
// simples y el dominio real, sin codegen.
import 'package:arrow_maze_app/domain/entities/level.dart';
import 'package:arrow_maze_app/domain/ports/i_level_repository.dart';
import 'package:arrow_maze_app/domain/ports/i_player_repository.dart';
import 'package:arrow_maze_app/domain/ports/i_score_repository.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/score.dart';

export '../domain/support.dart';

// --- Fakes de los puertos de dominio ---

class FakeLevelRepository implements ILevelRepository {
  final Map<String, Level> levels;
  final Map<String, String> layouts;

  FakeLevelRepository({this.levels = const {}, this.layouts = const {}});

  @override
  Future<List<Level>> getAll() async => levels.values.toList();

  @override
  Future<Level?> getById(LevelId id) async => levels[id.value];

  @override
  Future<String> getLayoutJson(LevelId id) async {
    final json = layouts[id.value];
    if (json == null) throw StateError('sin layout para $id');
    return json;
  }
}

class FakePlayerRepository implements IPlayerRepository {
  final Set<LevelId> completed;
  final List<LevelId> marked = [];

  FakePlayerRepository({Set<LevelId>? completed}) : completed = completed ?? {};

  @override
  Future<Set<LevelId>> completedLevels() async => completed;

  @override
  Future<void> markCompleted(LevelId id) async {
    marked.add(id);
    completed.add(id);
  }
}

class FakeScoreRepository implements IScoreRepository {
  final List<(LevelId, Score)> saved = [];
  final Map<String, List<Score>> _byLevel = {};

  @override
  Future<void> save(LevelId levelId, Score score) async {
    saved.add((levelId, score));
    (_byLevel[levelId.value] ??= []).add(score);
  }

  @override
  Future<Score?> best(LevelId levelId) async {
    final list = _byLevel[levelId.value];
    if (list == null || list.isEmpty) return null;
    return ([...list]..sort()).first;
  }

  @override
  Future<List<Score>> leaderboard(LevelId levelId, {int limit = 10}) async {
    final list = [...?_byLevel[levelId.value]]..sort();
    return list.take(limit).toList();
  }
}
