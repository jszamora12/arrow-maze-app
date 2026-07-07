import 'dart:io';

import 'package:arrow_maze_app/adapters/models/score_data.dart';
import 'package:arrow_maze_app/framework/local/level_dao.dart';
import 'package:arrow_maze_app/framework/local/player_dao.dart';
import 'package:arrow_maze_app/framework/local/score_dao.dart';
import 'package:arrow_maze_app/framework/local/session_dao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../../adapters/support.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  group('LevelDao', () {
    test('should_roundtrip_catalog_when_saved_and_read', () async {
      // Arrange
      final dao = LevelDao(await Hive.openBox<dynamic>(LevelDao.boxName));

      // Act
      await dao.saveLevels([levelData(), levelData(id: 'L2', number: 2)]);
      final restored = await dao.readLevels();

      // Assert
      expect(restored, hasLength(2));
      expect(restored.first.id, 'L1');
      expect(restored.first.layoutJson, sampleLayoutJson);
    });

    test('should_return_empty_list_when_cache_is_cold', () async {
      final dao = LevelDao(await Hive.openBox<dynamic>(LevelDao.boxName));

      expect(await dao.readLevels(), isEmpty);
    });
  });

  group('PlayerDao', () {
    test('should_accumulate_completed_ids_without_duplicates', () async {
      // Arrange
      final dao = PlayerDao(await Hive.openBox<dynamic>(PlayerDao.boxName));

      // Act
      await dao.addCompletedLevelId('L1');
      await dao.addCompletedLevelId('L1'); // repetido a propósito
      await dao.addCompletedLevelId('L2');

      // Assert
      expect(await dao.readCompletedLevelIds(), {'L1', 'L2'});
    });
  });

  group('ScoreDao', () {
    test('should_append_scores_per_level_when_saving', () async {
      // Arrange
      final dao = ScoreDao(await Hive.openBox<dynamic>(ScoreDao.boxName));
      const first = ScoreData(points: 100, moves: 5, timeSeconds: 40);
      const second = ScoreData(points: 300, moves: 3, timeSeconds: 25);

      // Act
      await dao.saveScore('L1', first);
      await dao.saveScore('L1', second);

      // Assert
      final scores = await dao.readScores('L1');
      expect(scores, hasLength(2));
      expect(scores.last.points, 300);
      expect(await dao.readScores('L2'), isEmpty);
    });
  });

  group('SessionDao', () {
    test('should_report_authenticated_when_token_saved', () async {
      // Arrange
      final dao = SessionDao(await Hive.openBox<dynamic>(SessionDao.boxName));
      expect(await dao.isAuthenticated(), isFalse);

      // Act
      await dao.saveToken('jwt-abc');

      // Assert
      expect(await dao.isAuthenticated(), isTrue);
      expect(await dao.authToken(), 'jwt-abc');
    });

    test('should_clear_session_when_token_removed', () async {
      // Arrange
      final dao = SessionDao(await Hive.openBox<dynamic>(SessionDao.boxName));
      await dao.saveToken('jwt-abc');

      // Act
      await dao.clearToken();

      // Assert
      expect(await dao.isAuthenticated(), isFalse);
      expect(await dao.authToken(), isNull);
    });
  });
}
