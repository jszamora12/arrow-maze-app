import 'package:arrow_maze_app/adapters/models/score_data.dart';
import 'package:arrow_maze_app/framework/remote/api_client.dart';
import 'package:arrow_maze_app/framework/remote/auth_remote_gateway.dart';
import 'package:arrow_maze_app/framework/remote/level_remote_gateway.dart';
import 'package:arrow_maze_app/framework/remote/score_remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../adapters/support.dart';

/// ApiClient falso: responde con datos precargados y registra las llamadas.
class FakeApiClient implements ApiClient {
  final Map<String, dynamic> getResponses;
  final Map<String, dynamic> postResponses;
  final List<(String, Object?)> posts = [];
  final List<(String, Map<String, dynamic>?)> gets = [];

  FakeApiClient({this.getResponses = const {}, this.postResponses = const {}});

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    gets.add((path, query));
    return getResponses[path];
  }

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    posts.add((path, body));
    return postResponses[path];
  }
}

void main() {
  group('LevelRemoteGateway', () {
    test('should_map_response_to_level_data_when_fetching', () async {
      // Arrange
      final api = FakeApiClient(getResponses: {
        '/levels': [levelData().toJson(), levelData(id: 'L2', number: 2).toJson()],
      });
      final gateway = LevelRemoteGateway(api);

      // Act
      final levels = await gateway.fetchLevels();

      // Assert
      expect(levels, hasLength(2));
      expect(levels.first.id, 'L1');
      expect(levels.first.parMoves, 2);
    });
  });

  group('ScoreRemoteGateway', () {
    test('should_post_score_payload_when_submitting', () async {
      // Arrange
      final api = FakeApiClient();
      final gateway = ScoreRemoteGateway(api);

      // Act
      await gateway.submitScore(
        recordId: 'r1',
        levelId: 'L1',
        score: const ScoreData(points: 500, moves: 4, timeSeconds: 20),
      );

      // Assert: el payload respeta el contrato del backend (sin userId:
      // el servidor lo toma del token)
      expect(api.posts.single.$1, '/scores');
      expect(api.posts.single.$2, {
        'recordId': 'r1',
        'levelId': 'L1',
        'points': 500,
        'moves': 4,
        'time': 20,
      });
    });

    test('should_map_leaderboard_points_when_fetching', () async {
      // Arrange
      final api = FakeApiClient(getResponses: {
        '/scores/leaderboard/level': [
          {'userId': 'u1', 'username': 'alice', 'points': 900, 'position': 1},
        ],
      });
      final gateway = ScoreRemoteGateway(api);

      // Act
      final scores = await gateway.fetchLevelLeaderboard('L1', limit: 5);

      // Assert
      expect(scores.single.points, 900);
      expect(api.gets.single.$2, {'levelId': 'L1', 'limit': 5});
    });
  });

  group('AuthRemoteGateway', () {
    test('should_return_token_when_registering', () async {
      // Arrange
      final api = FakeApiClient(postResponses: {
        '/auth/register': {'token': 'jwt-nuevo'},
      });
      final gateway = AuthRemoteGateway(api);

      // Act
      final token = await gateway.register(
        userId: 'u1',
        email: 'a@b.com',
        username: 'alice',
        password: 'secret123',
      );

      // Assert
      expect(token, 'jwt-nuevo');
    });

    test('should_return_token_when_logging_in', () async {
      final api = FakeApiClient(postResponses: {
        '/auth/login': {'token': 'jwt-login'},
      });

      final token = await AuthRemoteGateway(api)
          .login(email: 'a@b.com', password: 'secret123');

      expect(token, 'jwt-login');
    });
  });
}
