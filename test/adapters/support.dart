// Fakes y fixtures compartidos para los tests de la capa de datos.
import 'package:arrow_maze_app/adapters/models/level_data.dart';
import 'package:arrow_maze_app/adapters/models/score_data.dart';
import 'package:arrow_maze_app/adapters/repositories/data_sources.dart';
import 'package:arrow_maze_app/application/ports/i_session_provider.dart';

/// Layout mínimo válido para el Director del dominio.
const String sampleLayoutJson = '{"id":"board-1",'
    '"cells":[{"id":"t-0-0","type":"floor","row":0,"col":0},'
    '{"id":"t-0-1","type":"floor","row":0,"col":1}],'
    '"arrows":[{"id":"a1","color":0,"direction":"right",'
    '"body":[{"row":0,"col":0}]}]}';

LevelData levelData({
  String id = 'L1',
  int number = 1,
  String difficulty = 'easy',
  int? timeLimitSeconds,
}) =>
    LevelData(
      id: id,
      number: number,
      difficulty: difficulty,
      layoutJson: sampleLayoutJson,
      parMoves: 2,
      timeLimitSeconds: timeLimitSeconds,
    );

class FakeLevelRemote implements ILevelRemoteDataSource {
  List<LevelData> levels;
  bool failing;
  int calls = 0;

  FakeLevelRemote({this.levels = const [], this.failing = false});

  @override
  Future<List<LevelData>> fetchLevels() async {
    calls++;
    if (failing) throw Exception('red caída');
    return levels;
  }
}

class FakeLevelLocal implements ILevelLocalDataSource {
  List<LevelData> stored = [];
  int catalogVersion = 0;

  @override
  Future<List<LevelData>> readLevels() async => stored;

  @override
  Future<void> saveLevels(List<LevelData> levels) async => stored = levels;

  @override
  Future<int> readCatalogVersion() async => catalogVersion;

  @override
  Future<void> saveCatalogVersion(int version) async =>
      catalogVersion = version;
}

class FakeProgressLocal implements IProgressLocalDataSource {
  final Set<String> completed = {};

  @override
  Future<Set<String>> readCompletedLevelIds() async => completed;

  @override
  Future<void> addCompletedLevelId(String levelId) async =>
      completed.add(levelId);
}

class FakeScoreLocal implements IScoreLocalDataSource {
  final Map<String, List<ScoreData>> stored = {};

  @override
  Future<void> saveScore(String levelId, ScoreData score) async =>
      (stored[levelId] ??= []).add(score);

  @override
  Future<List<ScoreData>> readScores(String levelId) async =>
      stored[levelId] ?? [];
}

class FakeScoreRemote implements IScoreRemoteDataSource {
  List<ScoreData> leaderboardResponse;
  bool failing;
  final List<(String, String, ScoreData)> submitted = [];

  FakeScoreRemote({this.leaderboardResponse = const [], this.failing = false});

  @override
  Future<void> submitScore({
    required String recordId,
    required String levelId,
    required ScoreData score,
  }) async {
    if (failing) throw Exception('red caída');
    submitted.add((recordId, levelId, score));
  }

  @override
  Future<List<ScoreData>> fetchLevelLeaderboard(
    String levelId, {
    int limit = 10,
  }) async {
    if (failing) throw Exception('red caída');
    return leaderboardResponse;
  }
}

class FakeSession implements ISessionProvider {
  final bool authenticated;

  FakeSession({required this.authenticated});

  @override
  Future<bool> isAuthenticated() async => authenticated;

  @override
  Future<String?> authToken() async => authenticated ? 'token' : null;

  @override
  Future<String?> get currentUsername async => authenticated ? 'player' : null;
}
